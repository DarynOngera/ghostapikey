#!/usr/bin/env elixir
# Generates test key configuration for key_vault_pure.
#
# Usage:
#   mix run priv/generate_test_key.exs
#
# This will print config values to paste into config/config.exs.
# The actual API key is printed for verification purposes only.
# In production, the API key would never be output.

defmodule KeyGenerator do
  def run do
    # 1. Generate random KEK fragment (32 bytes)
    kek_fragment = :crypto.strong_rand_bytes(32)

    # 2. Derive KEK the same way Vault does
    b = :crypto.hash(:sha256, Atom.to_string(KeyVaultPure.Vault))
    kek = :crypto.hash(:sha256, kek_fragment <> b)

    # 3. Generate the actual API key (e.g. 32 random bytes)
    api_key = :crypto.strong_rand_bytes(32)

    # 4. Generate random nonce and encrypt
    nonce = :crypto.strong_rand_bytes(12)
    {ciphertext, tag} = :crypto.crypto_one_time_aead(:aes_256_gcm, kek, nonce, api_key, "", true)

    IO.puts("""
    # Paste these into config/config.exs:

    config :key_vault_pure,
      kek_fragment_hex: "#{Base.encode16(kek_fragment, case: :lower)}",
      key_ciphertext_hex: "#{Base.encode16(ciphertext, case: :lower)}",
      key_nonce_hex: "#{Base.encode16(nonce, case: :lower)}",
      key_tag_hex: "#{Base.encode16(tag, case: :lower)}"

    # Verification (DO NOT log in production!):
    # API key (hex): #{Base.encode16(api_key, case: :lower)}
    """)
  end
end

Code.require_file("../../mix.exs", __DIR__)
KeyGenerator.run()
