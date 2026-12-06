# RuntimeSecretMacro

RuntimeSecretMacro is an independent Swift macro package for reducing the visibility of static string literals in compiled applications.

## Requirements

- Swift 6.0 or later
- Swift Package Manager
- iOS 15, macOS 12, tvOS 15, watchOS 9, or visionOS 1

## Installation

```swift
.package(url: "https://github.com/guoPhineas/RuntimeSecretMacro.git", branch: "main")
```

Add the `RuntimeSecretMacro` product to the target that uses the macro.

## Usage

```swift
import RuntimeSecretMacro

let value: String = #Secret("example-value")
```

`#Secret` accepts a static string literal and expands to a runtime expression that returns the original `String`. No separate reveal or decode call is required. Empty strings, Unicode, and escaped characters are supported.

Non-literal expressions and string interpolation are rejected at compile time because their values are not available during macro expansion.

## Implementation

```text
Compile time: String → UTF-8 bytes → Base64 → shuffle and XOR → emitted arrays
Runtime:      emitted arrays → reverse XOR and shuffle → Base64 decode → String
```

During compilation, the macro:

1. Encodes the literal's UTF-8 bytes as standard Base64 with padding and no line breaks.
2. Generates a deterministic shuffle order and a nonzero XOR mask for each byte.
3. Emits the obfuscated bytes, masks, and original positions into the expanded expression.

At runtime, `_RuntimeSecretDecoder` restores the Base64 bytes, decodes them, and constructs the original UTF-8 `String`. Malformed Base64 triggers a precondition failure because it indicates an invalid generated representation.

Base64 produces `4 × ceil(n / 3)` bytes for `n` UTF-8 input bytes, increasing the number of bytes, masks, and positions emitted by the macro. It is an encoding step, not encryption.

The public macro API is unchanged. The generated representation has changed, so consumers must rebuild macro call sites together with the updated runtime decoder.

## Security boundary

This package is an obfuscation mechanism, not secure storage. The value must eventually exist in the application process and can be recovered by an attacker with runtime debugging, memory inspection, hooking, or advanced reverse engineering capabilities. Do not use it as the only protection for high-value credentials or signing authorities.

The decoder overwrites its temporary Base64 buffer and decoded data on a best-effort basis. This does not guarantee that all copies are erased: Foundation and Swift may create intermediate copies, and the returned string remains in process memory.

Applications remain responsible for authorization, rate limiting, replay prevention, credential rotation, and least-privilege access control.

## Testing

Run the package tests locally:

```sh
swift test
```

Tests cover ASCII, Unicode, escaped characters, empty strings, all three Base64 padding cases, embedded null bytes, line endings, and a known Base64 fixture with shuffled and XOR-masked bytes.

## Repository layout

- `Sources/RuntimeSecretMacro`: public macro declaration and runtime decoder
- `Sources/RuntimeSecretMacroMacros`: compiler-side macro expansion
- `Tests/RuntimeSecretMacroTests`: macro behavior tests
