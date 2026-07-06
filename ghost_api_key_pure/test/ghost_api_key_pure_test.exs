defmodule GhostApiKeyPureTest do
  use ExUnit.Case

  test "use_key passes the decrypted key to the function" do
    GhostApiKeyPure.use_key(fn key ->
      assert is_binary(key)
      assert byte_size(key) == 32
    end)
  end

  test "use_key works with a downstream call" do
    result =
      GhostApiKeyPure.use_key(fn key ->
        # Simulate using the key with an HMAC
        :crypto.mac(:hmac, :sha256, key, "test payload")
      end)

    assert is_binary(result)
    assert byte_size(result) == 32
  end

  test "sys.get_state does not expose the key" do
    pid = Process.whereis(GhostApiKeyPure.Vault)
    state = :sys.get_state(pid)

    # The state should contain a function, NOT the raw key
    assert Map.has_key?(state, :key_fun)
    assert is_function(state.key_fun)
    refute is_binary(state.key_fun)
  end
end
