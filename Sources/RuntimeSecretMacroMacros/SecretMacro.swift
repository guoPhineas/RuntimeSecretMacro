//
//  SecretMacro.swift
//  RuntimeSecretMacroMacros
//
//  Created by Phineas Guo on 2026/9/13.
//

import Foundation
import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct SecretMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard
            let expression = node.arguments.first?.expression,
            let literal = expression.as(StringLiteralExprSyntax.self),
            let value = literal.representedLiteralValue
        else {
            throw SecretMacroError.requiresStaticStringLiteral
        }

        let base64Bytes = Data(value.utf8).base64EncodedData()
        let obfuscated = Obfuscator.obfuscate(Array(base64Bytes))
        let encodedBytes = listLiteral(obfuscated.encodedBytes)
        let masks = listLiteral(obfuscated.masks)
        let positions = listLiteral(obfuscated.positions)

        return """
            RuntimeSecretMacro._RuntimeSecretDecoder.decode(
                encodedBytes: [\(raw: encodedBytes)],
                masks: [\(raw: masks)],
                positions: [\(raw: positions)]
            )
            """
    }

    private static func listLiteral<T: BinaryInteger>(_ values: [T]) -> String {
        values.map { value in String(value) }.joined(separator: ", ")
    }
}

private enum SecretMacroError: Error, CustomStringConvertible {
    case requiresStaticStringLiteral

    var description: String {
        switch self {
        case .requiresStaticStringLiteral:
            "#Secret requires a static string literal without interpolation"
        }
    }
}

private enum Obfuscator {
    struct Result {
        let encodedBytes: [UInt8]
        let masks: [UInt8]
        let positions: [Int]
    }

    static func obfuscate(_ bytes: [UInt8]) -> Result {
        guard !bytes.isEmpty else {
            return Result(encodedBytes: [], masks: [], positions: [])
        }

        var generator = DeterministicGenerator(seed: seed(for: bytes))
        var positions = Array(bytes.indices)

        if positions.count > 1 {
            for upperBound in stride(from: positions.count - 1, through: 1, by: -1) {
                let selected = Int(generator.next() % UInt64(upperBound + 1))
                positions.swapAt(upperBound, selected)
            }
        }

        var masks = [UInt8]()
        var encodedBytes = [UInt8]()
        masks.reserveCapacity(bytes.count)
        encodedBytes.reserveCapacity(bytes.count)

        for position in positions {
            let candidate = UInt8(truncatingIfNeeded: generator.next())
            let mask = candidate == 0 ? UInt8(0xA5) : candidate
            masks.append(mask)
            encodedBytes.append(bytes[position] ^ mask)
        }

        return Result(
            encodedBytes: encodedBytes,
            masks: masks,
            positions: positions
        )
    }

    private static func seed(for bytes: [UInt8]) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in bytes {
            hash ^= UInt64(byte)
            hash &*= 0x100000001b3
        }
        hash ^= UInt64(bytes.count) &* 0x9E3779B97F4A7C15
        return hash == 0 ? 0xD1B54A32D192ED03 : hash
    }
}

private struct DeterministicGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state ^= state >> 12
        state ^= state << 25
        state ^= state >> 27
        return state &* 0x2545F4914F6CDD1D
    }
}

@main
struct RuntimeSecretMacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        SecretMacro.self,
    ]
}
