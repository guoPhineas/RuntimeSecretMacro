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
}
