//
//  RuntimeSecretMacro.swift
//  RuntimeSecretMacro
//
//  Created by Phineas Guo on 2026/9/13.
//

/// Obfuscates a string literal in the compiled binary and reconstructs it only
/// when the returned value is accessed at runtime.
///
/// The literal's UTF-8 bytes are Base64-encoded before obfuscation. Runtime
/// decoding reverses both transformations.
///
/// This macro raises the cost of basic static inspection, but it is not secure
/// secret storage. A value distributed in an application can still be recovered
/// by an attacker who controls that application's process.
///
/// Only static string literals are accepted. String interpolation is rejected.
///
/// ```swift
/// let secret: String = #Secret("development-registration-key")
/// ```
@freestanding(expression)
public macro Secret(_ value: String) -> String =
    #externalMacro(module: "RuntimeSecretMacroMacros", type: "SecretMacro")
