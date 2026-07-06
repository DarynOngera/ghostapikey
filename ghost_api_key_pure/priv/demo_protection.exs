#!/usr/bin/env elixir
# Demonstrates what the Pure Elixir approach protects against.
#
# Usage:
#   mix run priv/demo_protection.exs

IO.puts("=" <> String.duplicate("=", 70))
IO.puts("  Demo: Pure Elixir Vault Protection")
IO.puts("=" <> String.duplicate("=", 70))
IO.puts("")

vault_pid = Process.whereis(GhostApiKeyPure.Vault)
IO.puts("Vault process: #{inspect(vault_pid)}")
IO.puts("")

# 1. Show that use_key works
IO.puts("--- 1. use_key/1 passes the plaintext key ---")

GhostApiKeyPure.use_key(fn key ->
  IO.puts("  Key received (hex): #{Base.encode16(key, case: :lower)}")
  IO.puts("  Key size: #{byte_size(key)} bytes")
end)

IO.puts("")

# 2. Show :sys.get_state does not expose the key
IO.puts("--- 2. :sys.get_state/1 does NOT expose the key ---")
state = :sys.get_state(vault_pid)
IO.puts("  State: #{inspect(state)}")
IO.puts("  Key in state? #{is_binary(state.key_fun.()) |> inspect()}")

IO.puts(
  "  (The closure IS callable, but the raw key is not visible in Observer or sys.get_state)"
)

IO.puts("")

# 3. Show that the key_fun returns the key when called
IO.puts("--- 3. The closure still works ---")
plaintext = state.key_fun.()
IO.puts("  Closure returns key (hex): #{Base.encode16(plaintext, case: :lower)}")
IO.puts("  (This is expected - the application needs the key at runtime)")
IO.puts("")

IO.puts("=" <> String.duplicate("=", 70))
IO.puts("  Summary")
IO.puts("=" <> String.duplicate("=", 70))
IO.puts("")
IO.puts("  Protected from: Observer, :sys.get_state/1, dbg, crash dumps")
IO.puts("  NOT protected from: source/.beam reading, debugger attachment")
IO.puts("")
IO.puts("  The key is hidden from standard OTP introspection tooling")
IO.puts("  but NOT from someone who can read the source code or attach")
IO.puts("  a low-level debugger.")
IO.puts("")
