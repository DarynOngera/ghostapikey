# Threat Model — Vault POC

## Scope

The adversary is a **vendor developer** with source, build, and standard OTP-
tooling access (`Observer`, `:sys.get_state`, `dbg`, logs, crash dumps). The
adversary is **not** performing live process-memory forensics (`ptrace`, debugger
attach, core-dump analysis, runtime instrumentation).

Given that model, the concrete protection goal is:

> **Zero known residual copies of plaintext key material exist in ordinary,
> non-managed process memory once initialization completes, and the key is never
> nameable or inspectable via standard OTP tooling.**

This is a deliberately bounded scope. It does not claim "unbreakable under any
attacker."

## Protection matrix

| Attacker capability | Pure Elixir | Rust NIF |
|---------------------|-------------|----------|
| `Observer`, `:sys.get_state`, `dbg` | Protected | Protected |
| BEAM crash dumps | Protected | Protected |
| Source / `.beam` reading | **Not protected** | Protected |
| Debugger / `ptrace` / core dumps | **Not protected** | **Not protected** |
| NIF panic (VM crash) | N/A | **Not protected** |

## Non-goals (deliberately out of scope)

The following were evaluated and rejected for this repo because they are
disproportionate effort relative to the stated threat model, or because they are
a separate project entirely:

- Hardware enclaves (TPM, SGX, SEV, AWS Nitro Enclaves)
- libsodium-style guarded allocation (guard pages, canaries)
- Anti-debugging or anti-tracing checks
- Code / bytecode obfuscation
- Resistance to live-memory forensics (`ptrace`, debugger attach, core dumps)
- Key rotation or per-vendor key differentiation
- Multi-tenant or per-vendor key separation
