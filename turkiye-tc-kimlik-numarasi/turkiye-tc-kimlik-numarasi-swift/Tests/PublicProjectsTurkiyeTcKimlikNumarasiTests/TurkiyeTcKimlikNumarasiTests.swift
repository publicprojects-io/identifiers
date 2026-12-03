import Foundation
import XCTest
import PublicProjectsTurkiyeTcKimlikNumarasi

final class TurkiyeTcKimlikNumarasiTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("10000000146", nil),
        ("1234567890", .length),
        ("1234567890x", .characters),
        ("00000000146", .structure),
        ("20000000146", .checksum),
        ("§0000000146", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(TurkiyeTcKimlikNumarasi.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("10000000146", nil)
        XCTAssertTrue(TurkiyeTcKimlikNumarasi.isValid("10000000146"))
        let id = try TurkiyeTcKimlikNumarasi.parse("10000000146")
        sameBytes(id.value, TurkiyeTcKimlikNumarasi.compact("10000000146"))
        sameBytes(id.value, "10000000146")
        sameBytes(id.description, id.value)
        XCTAssertEqual(TurkiyeTcKimlikNumarasi("10000000146"), id)
        XCTAssertEqual(TurkiyeTcKimlikNumarasi(id.description), id)
        XCTAssertEqual(try TurkiyeTcKimlikNumarasi.parse(TurkiyeTcKimlikNumarasi.compact("10000000146")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try TurkiyeTcKimlikNumarasi.parse(TurkiyeTcKimlikNumarasi.compact("10000000146"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"10000000146\"]")
        XCTAssertEqual(try JSONDecoder().decode([TurkiyeTcKimlikNumarasi].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([TurkiyeTcKimlikNumarasi].self, from: Data("[\"§0000000146\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(TurkiyeTcKimlikNumarasi.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(TurkiyeTcKimlikNumarasi(value) == nil, want != nil)
            do {
                let id = try TurkiyeTcKimlikNumarasi.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, TurkiyeTcKimlikNumarasi.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = TurkiyeTcKimlikNumarasi.compact(value)
            sameBytes(TurkiyeTcKimlikNumarasi.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("10000000146".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = TurkiyeTcKimlikNumarasi.validate(value)
                _ = TurkiyeTcKimlikNumarasi.compact(value)
                _ = TurkiyeTcKimlikNumarasi(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = TurkiyeTcKimlikNumarasi.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = TurkiyeTcKimlikNumarasi.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = TurkiyeTcKimlikNumarasi.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = TurkiyeTcKimlikNumarasi.validate("§0000000146")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("00000000146", .structure)
        expect("20000000146", .checksum)
    }
}
