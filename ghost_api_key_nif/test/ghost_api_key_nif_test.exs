defmodule GhostApiKeyNifTest do
  use ExUnit.Case

  test "sign_request returns a 32-byte HMAC" do
    sig = GhostApiKeyNif.sign_request("hello")
    assert is_binary(sig)
    assert byte_size(sig) == 32
  end

  test "sign_request is deterministic" do
    assert GhostApiKeyNif.sign_request("hello") == GhostApiKeyNif.sign_request("hello")
  end

  test "different payloads produce different signatures" do
    refute GhostApiKeyNif.sign_request("hello") == GhostApiKeyNif.sign_request("world")
  end
end
