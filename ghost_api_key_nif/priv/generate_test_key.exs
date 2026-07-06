#!/usr/bin/env elixir
# Generates test key configuration for ghost_api_key_nif.
#
# Usage:
#   mix run priv/generate_test_key.exs
#
# Generates a random KEK and API key, encrypts the API key,
# and prints config values to paste into config/config.exs.

kek = :crypto.strong_rand_bytes(32)
api_key = :crypto.strong_rand_bytes(32)
nonce = :crypto.strong_rand_bytes(12)
{ciphertext, tag} = :crypto.crypto_one_time_aead(:aes_256_gcm, kek, nonce, api_key, "", true)

IO.puts("""
# Paste these into config/config.exs:

config :ghost_api_key_nif,
  kek_hex: "#{Base.encode16(kek, case: :lower)}",
  ciphertext_hex: "#{Base.encode16(ciphertext, case: :lower)}",
  nonce_hex: "#{Base.encode16(nonce, case: :lower)}",
  tag_hex: "#{Base.encode16(tag, case: :lower)}"

# Verification (DO NOT log in production!):
# API key (hex): #{Base.encode16(api_key, case: :lower)}
""")
