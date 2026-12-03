import Foundation
import XCTest
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

final class UnitedKingdomNationalHealthServiceNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("943 476 5919", nil),
        ("9434765919", nil),
        ("943 476 5900", nil),
        ("999 999 9999", nil),
        ("943 476 5918", .checksum),
        ("943 476 5960", .checksum),
        ("943 476 591", .length),
        ("943 476 59190", .length),
        ("943 476 591X", .characters),
        ("", .characters),
        ("9434765080", nil),
        ("9434765030", .checksum),
        ("9434765918", .checksum),
        ("§43 476 5919", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(UnitedKingdomNationalHealthServiceNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("943 476 5919", nil)
        XCTAssertTrue(UnitedKingdomNationalHealthServiceNumber.isValid("943 476 5919"))
        let id = try UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919")
        sameBytes(id.value, UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919"))
        sameBytes(id.value, "9434765919")
        sameBytes(id.description, id.value)
        XCTAssertEqual(UnitedKingdomNationalHealthServiceNumber("943 476 5919"), id)
        XCTAssertEqual(UnitedKingdomNationalHealthServiceNumber(id.description), id)
        XCTAssertEqual(try UnitedKingdomNationalHealthServiceNumber.parse(UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try UnitedKingdomNationalHealthServiceNumber.parse(UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"9434765919\"]")
        XCTAssertEqual(try JSONDecoder().decode([UnitedKingdomNationalHealthServiceNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([UnitedKingdomNationalHealthServiceNumber].self, from: Data("[\"§43 476 5919\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(UnitedKingdomNationalHealthServiceNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(UnitedKingdomNationalHealthServiceNumber(value) == nil, want != nil)
            do {
                let id = try UnitedKingdomNationalHealthServiceNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, UnitedKingdomNationalHealthServiceNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = UnitedKingdomNationalHealthServiceNumber.compact(value)
            sameBytes(UnitedKingdomNationalHealthServiceNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("943 476 5919".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = UnitedKingdomNationalHealthServiceNumber.validate(value)
                _ = UnitedKingdomNationalHealthServiceNumber.compact(value)
                _ = UnitedKingdomNationalHealthServiceNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = UnitedKingdomNationalHealthServiceNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = UnitedKingdomNationalHealthServiceNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = UnitedKingdomNationalHealthServiceNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = UnitedKingdomNationalHealthServiceNumber.validate("§43 476 5919")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksModulus11AndUnissuedTen() {
        expect("9434765080", nil)
        expect("9434765030", .checksum)
        expect("9434765918", .checksum)
    }
}
