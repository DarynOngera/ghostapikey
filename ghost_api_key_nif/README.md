# GhostApiKeyNif — Rust NIF-backed Vault

Stores a shared API key in Rust-native memory using `mlock` + `zeroize`.
The plaintext key never exists as an Erlang term and never crosses the NIF
boundary.

## How it works

1. During application boot, `GhostApiKeyNif.Native.init_vault/4` is called with
   hex-encoded ciphertext, nonce, KEK, and tag.
2. The Rust NIF decrypts the key (AES-256-GCM via `aes-gcm` crate) and stores
   it in a `SecureBuf` allocated on the native heap (`alloc` + `mlock`).
3. When the buffer is dropped (process exit / module reload), the memory is
   zeroed and unlocked (`munlock`).
4. `GhostApiKeyNif.sign_request/1` takes a payload binary and returns an
   HMAC-SHA256 signature computed inside the NIF — the key never leaves Rust.

## Limits

- `mlock` behavior is controlled by the `require_mlock` config flag. When `true`
  (default in production-like configs), an `mlock` failure is fatal. When `false`,
  a warning is logged and the vault continues with unlocked memory.
- A NIF panic crashes the entire BEAM VM.
- `OnceCell` means the vault cannot be re-initialized (intentional for POC).
- No process crash recovery — the key lives for the lifetime of the NIF module.

## Production secrets

The KEK and ciphertext in `config/config.exs` are test/demo values shipped with
the repo. In a real deployment, these values are still embedded in the release
artifact by design (no post-deploy secret injection), but you MUST generate a
fresh KEK and ciphertext for each release using `priv/generate_test_key.exs` and
NEVER reuse the checked-in demo values in production.

## Prerequisites

- Rust toolchain (`rustup` + `cargo`)

## Usage

```elixir
sig = GhostApiKeyNif.sign_request("payload")
# sig is a 32-byte HMAC-SHA256 binary
```

## Run

```bash
mix test
mix run priv/demo_protection.exs
mix run priv/generate_test_key.exs   # regenerate keys
```
