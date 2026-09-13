//
//  RuntimeSecretDecoder.swift
//  RuntimeSecretMacro
//
//  Created by Phineas Guo on 2026/9/13.
//

/// Runtime support for `#Secret` macro expansions.
///
/// This is public only because the expanded expression is compiled in the
/// consuming module. Call `#Secret` instead of using this type directly.
public enum _RuntimeSecretDecoder {
    /// Reconstructs a UTF-8 string from the representation emitted by
    /// `#Secret`.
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

        var decoded = [UInt8](repeating: 0, count: encodedBytes.count)
        defer {
            _ = decoded.withUnsafeMutableBytes { buffer in
                buffer.initializeMemory(as: UInt8.self, repeating: 0)
            }
        }

        for index in encodedBytes.indices {
            let destination = positions[index]
            precondition(
                decoded.indices.contains(destination),
                "Runtime secret contains an invalid byte position"
            )
            decoded[destination] = encodedBytes[index] ^ masks[index]
        }

        return String(decoding: decoded, as: UTF8.self)
    }
}
