# AGENTS.md — Vault POC

## Overview

Two Elixir Mix projects demonstrating approaches to secure API key storage
in vendor-hosted Elixir applications. See `README.md` for the full description.

## Project structure

```
/
├── ghostapikey.pdf              source document / threat model
├── ghost_api_key_pure/              Pure Elixir approach
│   ├── config/config.exs        KEK, ciphertext, nonce, tag (hex)
│   ├── lib/ghost_api_key_pure/      Application + Vault GenServer
│   ├── priv/                    Scripts (demo, key generation)
│   └── test/                    ExUnit tests
├── ghost_api_key_nif/               Rust NIF approach (rustler)
│   ├── config/config.exs        KEK, ciphertext, nonce, tag (hex)
│   ├── lib/ghost_api_key_nif/       Application + Native module stubs
│   ├── native/ghost_api_key_nif/src/    Rust NIF (crypto + secure buffer)
│   ├── priv/                    Scripts (demo, key generation)
│   └── test/                    ExUnit tests
├── README.md                    This file
└── AGENTS.md                    This file
```

## Commands

```bash
# Test
cd ghost_api_key_pure && mix test
cd ghost_api_key_nif && mix test

# Demo
cd ghost_api_key_pure && mix run priv/demo_protection.exs
cd ghost_api_key_nif && mix run priv/demo_protection.exs

# Regenerate test keys
cd ghost_api_key_pure && mix run priv/generate_test_key.exs
cd ghost_api_key_nif && mix run priv/generate_test_key.exs
```

## Key conventions

- All binary data in config is **hex-encoded lowercase strings**.
- The Rust NIF uses hex-encoded `String` parameters (not `Vec<u8>` or
  `rustler::Binary`) to avoid Rustler type decoding issues.
- The pure Elixir project derives the KEK via HMAC-SHA256 using the module name
  (`Atom.to_string(Vault)` → `"Elixir.GhostApiKeyPure.Vault"`) — this is important
  for KEK consistency across runs where config values are regenerated.
- OTP 27 changed `:crypto.crypto_one_time_aead` argument order — the newer
  6-arg form is `(Cipher, Key, IV, InText, AAD, EncFlag)`.

## Known issues

- `ghost_api_key_nif` calls `init_vault` during `Application.start/2`. If the NIF
  is already initialized it returns `:already_initialized` error (intentional
  guard for POC, but breaks `--no-start` workflows if not handled).
- `mlock` can fail silently on systems without permission; the POC treats this
  as non-fatal.
- No key rotation, HSM integration, or process crash recovery.
