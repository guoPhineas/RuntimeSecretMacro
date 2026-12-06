//
//  RuntimeSecretDecoder.swift
//  RuntimeSecretMacro
//
//  Created by Phineas Guo on 2026/9/13.
//

import Foundation

/// Runtime support for `#Secret` macro expansions.
///
/// This is public only because the expanded expression is compiled in the
/// consuming module. Call `#Secret` instead of using this type directly.
public enum _RuntimeSecretDecoder {
    /// Reverses obfuscation and Base64 encoding to reconstruct the UTF-8 string
    /// emitted by `#Secret`.
    @inline(never)
    public static func decode(
        encodedBytes: [UInt8],
        masks: [UInt8],
        positions: [Int]
    ) -> String {
        precondition(
            encodedBytes.count == masks.count && masks.count == positions.count,
            "Runtime secret components must have matching lengths"
        )

        var base64Bytes = [UInt8](repeating: 0, count: encodedBytes.count)
        defer {
            _ = base64Bytes.withUnsafeMutableBytes { buffer in
                buffer.initializeMemory(as: UInt8.self, repeating: 0)
            }
        }

        for index in encodedBytes.indices {
            let destination = positions[index]
            precondition(
                base64Bytes.indices.contains(destination),
                "Runtime secret contains an invalid byte position"
            )
            base64Bytes[destination] = encodedBytes[index] ^ masks[index]
        }

        guard var decoded = Data(base64Encoded: Data(base64Bytes)) else {
            preconditionFailure("Runtime secret contains invalid Base64 data")
        }
        defer {
            decoded.resetBytes(in: 0..<decoded.count)
        }

        return String(decoding: decoded, as: UTF8.self)
    }
}
