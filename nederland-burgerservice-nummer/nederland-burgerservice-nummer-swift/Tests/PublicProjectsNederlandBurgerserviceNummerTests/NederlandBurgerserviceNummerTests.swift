import Foundation
import XCTest
import PublicProjectsNederlandBurgerserviceNummer

final class NederlandBurgerserviceNummerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("111222333", nil),
        ("111222334", .checksum),
        ("000000000", .checksum),
        ("11122233", .length),
        ("11122233a", .characters),
        ("§11222333", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(NederlandBurgerserviceNummer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("111222333", nil)
        XCTAssertTrue(NederlandBurgerserviceNummer.isValid("111222333"))
        let id = try NederlandBurgerserviceNummer.parse("111222333")
        sameBytes(id.value, NederlandBurgerserviceNummer.compact("111222333"))
        sameBytes(id.value, "111222333")
        sameBytes(id.description, id.value)
        XCTAssertEqual(NederlandBurgerserviceNummer("111222333"), id)
        XCTAssertEqual(NederlandBurgerserviceNummer(id.description), id)
        XCTAssertEqual(try NederlandBurgerserviceNummer.parse(NederlandBurgerserviceNummer.compact("111222333")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try NederlandBurgerserviceNummer.parse(NederlandBurgerserviceNummer.compact("111222333"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"111222333\"]")
        XCTAssertEqual(try JSONDecoder().decode([NederlandBurgerserviceNummer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([NederlandBurgerserviceNummer].self, from: Data("[\"§11222333\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(NederlandBurgerserviceNummer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(NederlandBurgerserviceNummer(value) == nil, want != nil)
            do {
                let id = try NederlandBurgerserviceNummer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, NederlandBurgerserviceNummer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = NederlandBurgerserviceNummer.compact(value)
            sameBytes(NederlandBurgerserviceNummer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("111222333".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = NederlandBurgerserviceNummer.validate(value)
                _ = NederlandBurgerserviceNummer.compact(value)
                _ = NederlandBurgerserviceNummer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = NederlandBurgerserviceNummer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = NederlandBurgerserviceNummer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = NederlandBurgerserviceNummer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = NederlandBurgerserviceNummer.validate("§11222333")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksElfproefAndRejectsAllZeros() {
        expect("111222333", nil)
        expect("000000000", .checksum)
        expect("111222334", .checksum)
    }
}
