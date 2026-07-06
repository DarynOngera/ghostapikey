#!/usr/bin/env elixir
# Demonstrates what the NIF-backed approach protects against.
#
# Usage:
#   mix run priv/demo_protection.exs

IO.puts("=" <> String.duplicate("=", 70))
IO.puts("  Demo: NIF-backed Vault Protection")
IO.puts("=" <> String.duplicate("=", 70))
IO.puts("")

IO.puts("--- 1. sign_request/1 produces an HMAC-SHA256 signature ---")
signature = GhostApiKeyNif.sign_request("test payload")
IO.puts("  Signature (hex): #{Base.encode16(signature, case: :lower)}")
IO.puts("  Signature size: #{byte_size(signature)} bytes")
IO.puts("")

IO.puts("--- 2. Same payload produces the same signature ---")
sig2 = GhostApiKeyNif.sign_request("test payload")
IO.puts("  Signatures match? #{signature == sig2}")
IO.puts("")

IO.puts("--- 3. Different payload produces different signature ---")
sig3 = GhostApiKeyNif.sign_request("different payload")
IO.puts("  Signatures differ? #{signature != sig3}")
IO.puts("")

IO.puts("--- 4. The key is NOT accessible from Elixir ---")
IO.puts("  There is NO get_key() function.")
IO.puts("  The key bytes never cross the NIF boundary.")
IO.puts("")

IO.puts("=" <> String.duplicate("=", 70))
IO.puts("  Summary")
IO.puts("=" <> String.duplicate("=", 70))
IO.puts("")
IO.puts("  Protected from: Observer, :sys.get_state/1, dbg, crash dumps,")
IO.puts("                 and even source/.beam reading (no plaintext term)")
IO.puts("  NOT protected from: NIF panic (crashes the VM), debugger attachment")
IO.puts("")
IO.puts("  The key never exists as an Erlang term. It lives only in Rust-native")
IO.puts("  managed memory (mlock'd, zeroed on drop).")
IO.puts("")
