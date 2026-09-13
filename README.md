# RuntimeSecretMacro

`RuntimeSecretMacro` obfuscates static Swift string literals so they are not stored as contiguous plaintext strings in a compiled application.

```swift
import RuntimeSecretMacro

let value: String = #Secret("example-value")
```

## Security boundary

This package is an obfuscation tool, not secure secret storage. The value must be reconstructed inside the application process and can therefore be recovered by an attacker who can inspect or control that process. Do not use it as the only protection for high-value credentials or signing authorities.

Applications remain responsible for appropriate authorization, rate limiting, replay prevention, credential rotation, and least-privilege access controls.

The macro expression directly returns a `String`; no reveal or decode method is required. The decoder overwrites its temporary byte buffer on a best-effort basis, but the returned Swift string necessarily remains in process memory and can be inspected at runtime.

Only static string literals are accepted. String interpolation is rejected at compile time.
