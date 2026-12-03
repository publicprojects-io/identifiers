import Foundation
import XCTest
import PublicProjectsUkrayinaRnokpp

final class UkrayinaRnokppTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("3006321856", nil),
        ("300632185", .length),
        ("0006321856", .checksum),
        ("§006321856", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(UkrayinaRnokpp.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("3006321856", nil)
        XCTAssertTrue(UkrayinaRnokpp.isValid("3006321856"))
        let id = try UkrayinaRnokpp.parse("3006321856")
        sameBytes(id.value, UkrayinaRnokpp.compact("3006321856"))
        sameBytes(id.value, "3006321856")
        sameBytes(id.description, id.value)
        XCTAssertEqual(UkrayinaRnokpp("3006321856"), id)
        XCTAssertEqual(UkrayinaRnokpp(id.description), id)
        XCTAssertEqual(try UkrayinaRnokpp.parse(UkrayinaRnokpp.compact("3006321856")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try UkrayinaRnokpp.parse(UkrayinaRnokpp.compact("3006321856"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"3006321856\"]")
        XCTAssertEqual(try JSONDecoder().decode([UkrayinaRnokpp].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([UkrayinaRnokpp].self, from: Data("[\"§006321856\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(UkrayinaRnokpp.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(UkrayinaRnokpp(value) == nil, want != nil)
            do {
                let id = try UkrayinaRnokpp.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, UkrayinaRnokpp.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = UkrayinaRnokpp.compact(value)
            sameBytes(UkrayinaRnokpp.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("3006321856".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = UkrayinaRnokpp.validate(value)
                _ = UkrayinaRnokpp.compact(value)
                _ = UkrayinaRnokpp(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = UkrayinaRnokpp.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = UkrayinaRnokpp.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = UkrayinaRnokpp.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = UkrayinaRnokpp.validate("§006321856")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("300632185", .length)
        expect("0006321856", .checksum)
    }
}
