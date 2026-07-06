use aes_gcm::{aead::Aead, Aes256Gcm, KeyInit, Nonce};
use hmac::{Hmac, Mac};
use once_cell::sync::OnceCell;
use rustler::types::atom;
use rustler::{Atom, NifResult};
use sha2::Sha256;
use std::alloc::{alloc, dealloc, Layout};
use zeroize::{Zeroize, Zeroizing};

unsafe impl Send for SecureBuf {}
unsafe impl Sync for SecureBuf {}

struct SecureBuf {
    ptr: *mut u8,
    len: usize,
    layout: Layout,
}

#[derive(Debug)]
enum SecureBufError {
    AllocFailed,
    MlockFailed,
}

impl SecureBuf {
    fn new(len: usize, require_mlock: bool) -> Result<Self, SecureBufError> {
        let layout = Layout::from_size_align(len, 1).map_err(|_| SecureBufError::AllocFailed)?;
        let ptr = unsafe { alloc(layout) };
        if ptr.is_null() {
            return Err(SecureBufError::AllocFailed);
        }
        let ret = unsafe { libc::mlock(ptr as *mut libc::c_void, len) };
        if ret != 0 {
            if require_mlock {
                unsafe { dealloc(ptr, layout) };
                return Err(SecureBufError::MlockFailed);
            }
            log::warn!("mlock failed (non-fatal): errno={}", ret);
        }
        Ok(SecureBuf { ptr, len, layout })
    }

    fn as_slice(&self) -> &[u8] {
        unsafe { std::slice::from_raw_parts(self.ptr, self.len) }
    }

    fn as_mut_slice(&mut self) -> &mut [u8] {
        unsafe { std::slice::from_raw_parts_mut(self.ptr, self.len) }
    }
}

impl Drop for SecureBuf {
    fn drop(&mut self) {
        let slice = self.as_mut_slice();
        slice.zeroize();
        let _ = unsafe { libc::munlock(self.ptr as *mut libc::c_void, self.len) };
        unsafe { dealloc(self.ptr, self.layout) };
    }
}

static KEY: OnceCell<SecureBuf> = OnceCell::new();

fn hex_decode(s: &str) -> Result<Vec<u8>, ()> {
    if s.len() % 2 != 0 {
        return Err(());
    }
    (0..s.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&s[i..i + 2], 16).map_err(|_| ()))
        .collect()
}

fn hex_encode(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{:02x}", b)).collect()
}

#[rustler::nif]
fn ping() -> NifResult<Atom> {
    Ok(atom::ok())
}

#[rustler::nif]
fn init_vault(
    ciphertext_hex: String,
    nonce_hex: String,
    kek_hex: String,
    tag_hex: String,
    require_mlock: bool,
) -> NifResult<Atom> {
    let ct =
        Zeroizing::new(hex_decode(&ciphertext_hex).map_err(|_| rustler::Error::Atom("bad_hex"))?);
    let n = Zeroizing::new(hex_decode(&nonce_hex).map_err(|_| rustler::Error::Atom("bad_hex"))?);
    let k = Zeroizing::new(hex_decode(&kek_hex).map_err(|_| rustler::Error::Atom("bad_hex"))?);
    let t = Zeroizing::new(hex_decode(&tag_hex).map_err(|_| rustler::Error::Atom("bad_hex"))?);

    if n.len() != 12 {
        return Err(rustler::Error::Atom("invalid_nonce"));
    }
    let nonce_ref = Nonce::from_slice(&n);

    let cipher =
        Aes256Gcm::new_from_slice(&k).map_err(|_| rustler::Error::Atom("invalid_key_length"))?;

    // Append tag to ciphertext for AEAD decryption
    let mut ct_with_tag = ct;
    ct_with_tag.extend_from_slice(&t);

    let plaintext = Zeroizing::new(
        cipher
            .decrypt(nonce_ref, ct_with_tag.as_slice())
            .map_err(|_| rustler::Error::Atom("decryption_failed"))?,
    );

    let mut buf = SecureBuf::new(plaintext.len(), require_mlock).map_err(|e| match e {
        SecureBufError::AllocFailed => rustler::Error::Atom("allocation_failed"),
        SecureBufError::MlockFailed => rustler::Error::Atom("mlock_required_failed"),
    })?;

    buf.as_mut_slice().copy_from_slice(&plaintext);

    KEY.set(buf)
        .map(|_| atom::ok())
        .map_err(|_| rustler::Error::Atom("already_initialized"))
}

#[rustler::nif]
fn sign_request(payload_hex: String) -> NifResult<String> {
    let payload = hex_decode(&payload_hex).map_err(|_| rustler::Error::Atom("bad_hex"))?;

    let key_buf = KEY.get().ok_or(rustler::Error::Atom("not_initialized"))?;

    let mut mac = <Hmac<Sha256> as Mac>::new_from_slice(key_buf.as_slice())
        .map_err(|_| rustler::Error::Atom("hmac_init_failed"))?;

    mac.update(&payload);
    let result = mac.finalize();
    Ok(hex_encode(&result.into_bytes()))
}

rustler::init!("Elixir.GhostApiKeyNif.Native");
