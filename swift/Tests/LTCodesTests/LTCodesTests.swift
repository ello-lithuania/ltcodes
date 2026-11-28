import Foundation
import XCTest
@testable import LTCodes

final class LTCodesTests: XCTestCase {

    /// test_vectors.json from the repository root (shared by every ltcodes version).
    private func vectors() throws -> [String: [String: [String]]] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // LTCodesTests
            .deletingLastPathComponent()   // Tests
            .deletingLastPathComponent()   // swift
            .deletingLastPathComponent()   // repository root
        let data = try Data(contentsOf: root.appendingPathComponent("test_vectors.json"))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: [String: [String]]])
    }

    func testSharedVectors() throws {
        let checks: [String: (String) -> Bool] = [
            "personal": LTCodes.isPersonalCode,
            "company": LTCodes.isCompanyCode,
            "vat": LTCodes.isVatNumber,
            "iban": LTCodes.isIban,
        ]
        let v = try vectors()
        XCTAssertEqual(Set(v.keys), Set(checks.keys))
        for (kind, check) in checks {
            for code in v[kind]?["valid"] ?? [] {
                XCTAssertTrue(check(code), "\(kind) should accept \(code)")
            }
            for code in v[kind]?["invalid"] ?? [] {
                XCTAssertFalse(check(code), "\(kind) should reject \(code)")
            }
        }
    }

    func testBirthDate() {
        XCTAssertEqual(LTCodes.birthDate("33309240064"), LTCodes.BirthDate(year: 1933, month: 9, day: 24))
        XCTAssertEqual(LTCodes.birthDate("33309240064")?.description, "1933-09-24")
        XCTAssertNil(LTCodes.birthDate("90000000009"))
        XCTAssertNil(LTCodes.birthDate("33302300064"))   // 30 February
    }

    func testKinds() {
        XCTAssertEqual(LTCodes.kinds("33309240064"), [.personal])
        XCTAssertEqual(LTCodes.kinds("110003978"), [.company])
        XCTAssertEqual(LTCodes.kinds("LT119511515"), [.vat])
        XCTAssertEqual(LTCodes.kinds("LT12 1000 0111 0100 1000"), [.iban])
        XCTAssertEqual(LTCodes.kinds("hello"), [])
    }
}
