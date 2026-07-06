defmodule KeyVaultNifTest do
  use ExUnit.Case

  test "sign_request returns a 32-byte HMAC" do
    sig = KeyVaultNif.sign_request("hello")
    assert is_binary(sig)
    assert byte_size(sig) == 32
  end

  test "sign_request is deterministic" do
    assert KeyVaultNif.sign_request("hello") == KeyVaultNif.sign_request("hello")
  end

  test "different payloads produce different signatures" do
    refute KeyVaultNif.sign_request("hello") == KeyVaultNif.sign_request("world")
  end
end
