defmodule GhostApiKeyNif do
  @moduledoc """
  POC for storing a shared API key using a Rust NIF (via rustler).

  The key is decrypted and stored inside a managed native buffer
  (mlock'd + zeroed on drop). The plaintext key never crosses into
  BEAM-managed memory as an Elixir term.

  All binary data is passed as hex-encoded strings to avoid Rustler
  type limitations.
  """
  def sign_request(payload) do
    sig_hex = GhostApiKeyNif.Native.sign_request(Base.encode16(payload, case: :lower))
    Base.decode16!(sig_hex, case: :mixed)
  end
end
