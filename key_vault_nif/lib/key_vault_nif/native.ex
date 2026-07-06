defmodule KeyVaultNif.Native do
  use Rustler,
    otp_app: :key_vault_nif,
    crate: "vault_nif"

  def ping, do: :erlang.nif_error(:nif_not_loaded)

  def init_vault(_ciphertext_hex, _nonce_hex, _kek_hex, _tag_hex) do
    :erlang.nif_error(:nif_not_loaded)
  end

  def sign_request(_payload_hex) do
    :erlang.nif_error(:nif_not_loaded)
  end
end
