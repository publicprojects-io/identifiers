import Foundation
import XCTest
import PublicProjectsUnitedStatesSocialSecurityNumber

final class UnitedStatesSocialSecurityNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("123-45-6789", nil),
        ("899-99-9999", nil),
        ("000-12-3456", .structure),
        ("666-12-3456", .structure),
        ("900-12-3456", .structure),
        ("123-00-6789", .structure),
        ("123-45-0000", .structure),
        ("123-45-678", .length),
        ("123-45-678x", .characters),
        ("000-45-6789", .structure),
        ("666-45-6789", .structure),
        ("900-45-6789", .structure),
        ("§23-45-6789", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(UnitedStatesSocialSecurityNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("123-45-6789", nil)
        XCTAssertTrue(UnitedStatesSocialSecurityNumber.isValid("123-45-6789"))
        let id = try UnitedStatesSocialSecurityNumber.parse("123-45-6789")
        sameBytes(id.value, UnitedStatesSocialSecurityNumber.compact("123-45-6789"))
        sameBytes(id.value, "123456789")
        sameBytes(id.description, id.value)
        XCTAssertEqual(UnitedStatesSocialSecurityNumber("123-45-6789"), id)
        XCTAssertEqual(UnitedStatesSocialSecurityNumber(id.description), id)
        XCTAssertEqual(try UnitedStatesSocialSecurityNumber.parse(UnitedStatesSocialSecurityNumber.compact("123-45-6789")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try UnitedStatesSocialSecurityNumber.parse(UnitedStatesSocialSecurityNumber.compact("123-45-6789"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"123456789\"]")
        XCTAssertEqual(try JSONDecoder().decode([UnitedStatesSocialSecurityNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([UnitedStatesSocialSecurityNumber].self, from: Data("[\"§23-45-6789\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(UnitedStatesSocialSecurityNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(UnitedStatesSocialSecurityNumber(value) == nil, want != nil)
            do {
                let id = try UnitedStatesSocialSecurityNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, UnitedStatesSocialSecurityNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = UnitedStatesSocialSecurityNumber.compact(value)
            sameBytes(UnitedStatesSocialSecurityNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("123-45-6789".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = UnitedStatesSocialSecurityNumber.validate(value)
                _ = UnitedStatesSocialSecurityNumber.compact(value)
                _ = UnitedStatesSocialSecurityNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = UnitedStatesSocialSecurityNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = UnitedStatesSocialSecurityNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = UnitedStatesSocialSecurityNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = UnitedStatesSocialSecurityNumber.validate("§23-45-6789")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksExcludedAreaGroupAndSerial() {
        expect("123-45-6789", nil)
        expect("000-45-6789", .structure)
        expect("666-45-6789", .structure)
        expect("900-45-6789", .structure)
        expect("123-00-6789", .structure)
        expect("123-45-0000", .structure)
    }
}
