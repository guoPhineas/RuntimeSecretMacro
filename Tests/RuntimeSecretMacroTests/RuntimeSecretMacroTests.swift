//
//  RuntimeSecretMacroTests.swift
//  RuntimeSecretMacroTests
//
//  Created by Phineas Guo on 2026/9/13.
//

import RuntimeSecretMacro
import XCTest

final class RuntimeSecretMacroTests: XCTestCase {
    func testRevealsASCIISecret() {
        let secret: String = #Secret("development-registration-key")

        XCTAssertEqual(secret, "development-registration-key")
    }

    func testRevealsUnicodeAndEscapedCharacters() {
        let secret: String = #Secret("S\n🔐\t\"secret\"")

        XCTAssertEqual(secret, "S\n🔐\t\"secret\"")
    }

    func testSupportsEmptySecret() {
        let secret: String = #Secret("")

        XCTAssertEqual(secret, "")
    }

    func testSupportsAllBase64PaddingLengths() {
        // One, two, and three UTF-8 bytes require two, one, and no padding bytes.
        XCTAssertEqual(#Secret("A"), "A")
        XCTAssertEqual(#Secret("AB"), "AB")
        XCTAssertEqual(#Secret("ABC"), "ABC")
    }

    func testPreservesEmbeddedNullAndLineEndings() {
        let secret: String = #Secret("before\0after\r\n")

        XCTAssertEqual(Array(secret.utf8), Array("before\0after\r\n".utf8))
    }

    func testDecoderReversesObfuscationBeforeBase64Decoding() {
        // "A" encodes as "QQ==" before shuffling and XOR masking.
        let secret = _RuntimeSecretDecoder.decode(
            encodedBytes: [60, 83, 62, 85],
            masks: [1, 2, 3, 4],
            positions: [2, 0, 3, 1]
        )

        XCTAssertEqual(secret, "A")
    }
}
