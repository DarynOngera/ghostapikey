# GhostApiKeyPure — Pure Elixir Vault

Stores a shared API key using `Process.flag(:sensitive, true)` + a closure
to hide it from Observer, `:sys.get_state`, `dbg`, and crash dumps.

## How it works

1. A GenServer (`GhostApiKeyPure.Vault`) starts during application boot.
2. It fetches the encrypted key and KEK from application config.
3. It decrypts the key using `:crypto.crypto_one_time_aead/6` (AES-256-GCM).
4. The plaintext key is wrapped in a closure and stored as `:sys.get_state`-safe
   state. The raw binary **is** on the process heap, but not observable via
   standard OTP introspection.

## Limits

- The plaintext key is still an Erlang term in memory.
- A debugger or core dump can recover it.
- Does not protect against source-code reading.

## Production secrets

The KEK fragment and ciphertext in `config/config.exs` are test/demo values
shipped with the repo. In a real deployment, these values are still embedded in
the release artifact by design (no post-deploy secret injection), but you MUST
generate a fresh KEK and ciphertext for each release using `priv/generate_test_key.exs`
and NEVER reuse the checked-in demo values in production.

## Usage

```elixir
GhostApiKeyPure.use_key(fn key ->
  # key is the 32-byte API key
  IO.inspect(byte_size(key))  # => 32
end)
```

## Run

```bash
mix test
mix run priv/demo_protection.exs
mix run priv/generate_test_key.exs   # regenerate keys
```
