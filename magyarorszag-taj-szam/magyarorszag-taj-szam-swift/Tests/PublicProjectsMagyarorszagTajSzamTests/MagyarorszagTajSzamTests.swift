import Foundation
import XCTest
import PublicProjectsMagyarorszagTajSzam

final class MagyarorszagTajSzamTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("111 111 110", nil),
        ("123 456 788", nil),
        ("123 456 789", .checksum),
        ("123 456 78", .length),
        ("123 456 78x", .characters),
        ("111 111 111", .checksum),
        ("§11 111 110", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(MagyarorszagTajSzam.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("111 111 110", nil)
        XCTAssertTrue(MagyarorszagTajSzam.isValid("111 111 110"))
        let id = try MagyarorszagTajSzam.parse("111 111 110")
        sameBytes(id.value, MagyarorszagTajSzam.compact("111 111 110"))
        sameBytes(id.value, "111111110")
        sameBytes(id.description, id.value)
        XCTAssertEqual(MagyarorszagTajSzam("111 111 110"), id)
        XCTAssertEqual(MagyarorszagTajSzam(id.description), id)
        XCTAssertEqual(try MagyarorszagTajSzam.parse(MagyarorszagTajSzam.compact("111 111 110")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try MagyarorszagTajSzam.parse(MagyarorszagTajSzam.compact("111 111 110"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"111111110\"]")
        XCTAssertEqual(try JSONDecoder().decode([MagyarorszagTajSzam].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([MagyarorszagTajSzam].self, from: Data("[\"§11 111 110\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(MagyarorszagTajSzam.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(MagyarorszagTajSzam(value) == nil, want != nil)
            do {
                let id = try MagyarorszagTajSzam.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, MagyarorszagTajSzam.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = MagyarorszagTajSzam.compact(value)
            sameBytes(MagyarorszagTajSzam.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("111 111 110".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = MagyarorszagTajSzam.validate(value)
                _ = MagyarorszagTajSzam.compact(value)
                _ = MagyarorszagTajSzam(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = MagyarorszagTajSzam.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = MagyarorszagTajSzam.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = MagyarorszagTajSzam.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = MagyarorszagTajSzam.validate("§11 111 110")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksAlternatingThreeSevenWeights() {
        expect("111 111 110", nil)
        expect("123 456 788", nil)
        expect("111 111 111", .checksum)
    }
}
