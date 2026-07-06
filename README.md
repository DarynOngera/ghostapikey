# Vault — POC: Secure API Key Storage in Vendor-Hosted Elixir Apps

Two proof-of-concept Elixir projects that store a shared API key encrypted at
rest, decrypting it only at runtime and keeping the plaintext out of OTP
introspection tools (Observer, `:sys.get_state`, crash dumps, `dbg`).

Based on the threat model described in `ghostapikey.pdf`.

## Approaches

- **[ghost_api_key_pure](./ghost_api_key_pure)** — Pure Elixir.
  Uses `Process.flag(:sensitive, true)` + a closure to hide the key from
  `:sys.get_state`, Observer, and crash dumps. The plaintext key exists as an
  Elixir term inside the process heap, so it is **not** protected from
  source-code reading or debugger attachment.

- **[ghost_api_key_nif](./ghost_api_key_nif)** — Rust NIF (rustler).
  Decrypts the key inside a Rust NIF and stores it in a native heap buffer
  (`mlock` + `zeroize` on drop). The plaintext key never becomes an Erlang
  term and never crosses the NIF boundary. Protected from the same threats as
  the pure approach plus source/.beam reading.

## Disclaimer

This is a **happy-path POC** — the simplest working implementation that
demonstrates the concepts. The design has **not** been audited or verified
for production use. Known gaps include:

- Error handling is minimal
- KEK generation / rotation / HSM integration is not addressed
- The Rust NIF project is not start-permanent safe (init_vault is called
  during application startup and will crash if called twice)
- No process crash recovery for the NIF-backed key (OnceCell is permanent)

## Running

```bash
# Pure Elixir
cd ghost_api_key_pure && mix test && mix run priv/demo_protection.exs

# NIF-backed (requires Rust)
cd ghost_api_key_nif && mix test && mix run priv/demo_protection.exs
```

Regenerate test keys (creates new random KEK + API key):

```bash
mix run priv/generate_test_key.exs
```

(Then paste the output into `config/config.exs`.)
