import Foundation
import XCTest
import PublicProjectsSchweizAhvNummer

final class SchweizAhvNummerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("756.9217.0769.85", nil),
        ("756.9217.0769.84", .checksum),
        ("757.9217.0769.85", .structure),
        ("756.9217.0769.8", .length),
        ("756.9217.0769.8x", .characters),
        ("756.9217.0706.00", nil),
        ("755.9217.0769.85", .structure),
        ("§56.9217.0769.85", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SchweizAhvNummer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("756.9217.0769.85", nil)
        XCTAssertTrue(SchweizAhvNummer.isValid("756.9217.0769.85"))
        let id = try SchweizAhvNummer.parse("756.9217.0769.85")
        sameBytes(id.value, SchweizAhvNummer.compact("756.9217.0769.85"))
        sameBytes(id.value, "7569217076985")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SchweizAhvNummer("756.9217.0769.85"), id)
        XCTAssertEqual(SchweizAhvNummer(id.description), id)
        XCTAssertEqual(try SchweizAhvNummer.parse(SchweizAhvNummer.compact("756.9217.0769.85")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SchweizAhvNummer.parse(SchweizAhvNummer.compact("756.9217.0769.85"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"7569217076985\"]")
        XCTAssertEqual(try JSONDecoder().decode([SchweizAhvNummer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SchweizAhvNummer].self, from: Data("[\"§56.9217.0769.85\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SchweizAhvNummer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SchweizAhvNummer(value) == nil, want != nil)
            do {
                let id = try SchweizAhvNummer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SchweizAhvNummer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SchweizAhvNummer.compact(value)
            sameBytes(SchweizAhvNummer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("756.9217.0769.85".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SchweizAhvNummer.validate(value)
                _ = SchweizAhvNummer.compact(value)
                _ = SchweizAhvNummer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SchweizAhvNummer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SchweizAhvNummer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SchweizAhvNummer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SchweizAhvNummer.validate("§56.9217.0769.85")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksCountryPrefixAndEan13() {
        expect("756.9217.0706.00", nil)
        expect("755.9217.0769.85", .structure)
        expect("756.9217.0769.84", .checksum)
    }
}
