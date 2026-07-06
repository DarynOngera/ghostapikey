defmodule GhostApiKeyNif.Native do
  use Rustler,
    otp_app: :ghost_api_key_nif,
    crate: "ghost_api_key_nif"

  def ping, do: :erlang.nif_error(:nif_not_loaded)

  def init_vault(_ciphertext_hex, _nonce_hex, _kek_hex, _tag_hex, _require_mlock) do
    :erlang.nif_error(:nif_not_loaded)
  end

  def sign_request(_payload_hex) do
    :erlang.nif_error(:nif_not_loaded)
  end
end
