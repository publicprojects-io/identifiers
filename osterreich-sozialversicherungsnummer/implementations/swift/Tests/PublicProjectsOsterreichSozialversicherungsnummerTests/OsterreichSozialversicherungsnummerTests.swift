import Foundation
import XCTest
import PublicProjectsOsterreichSozialversicherungsnummer

final class OsterreichSozialversicherungsnummerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1237 010180", nil),
        ("1238 010180", .checksum),
        ("1237 320180", .date),
        ("1237 01018", .length),
        ("0237010180", .structure),
        ("§237 010180", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(OsterreichSozialversicherungsnummer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1237 010180", nil)
        XCTAssertTrue(OsterreichSozialversicherungsnummer.isValid("1237 010180"))
        let id = try OsterreichSozialversicherungsnummer.parse("1237 010180")
        sameBytes(id.value, OsterreichSozialversicherungsnummer.compact("1237 010180"))
        sameBytes(id.value, "1237010180")
        sameBytes(id.description, id.value)
        XCTAssertEqual(OsterreichSozialversicherungsnummer("1237 010180"), id)
        XCTAssertEqual(OsterreichSozialversicherungsnummer(id.description), id)
        XCTAssertEqual(try OsterreichSozialversicherungsnummer.parse(OsterreichSozialversicherungsnummer.compact("1237 010180")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try OsterreichSozialversicherungsnummer.parse(OsterreichSozialversicherungsnummer.compact("1237 010180"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1237010180\"]")
        XCTAssertEqual(try JSONDecoder().decode([OsterreichSozialversicherungsnummer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([OsterreichSozialversicherungsnummer].self, from: Data("[\"§237 010180\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(OsterreichSozialversicherungsnummer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(OsterreichSozialversicherungsnummer(value) == nil, want != nil)
            do {
                let id = try OsterreichSozialversicherungsnummer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, OsterreichSozialversicherungsnummer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = OsterreichSozialversicherungsnummer.compact(value)
            sameBytes(OsterreichSozialversicherungsnummer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1237 010180".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = OsterreichSozialversicherungsnummer.validate(value)
                _ = OsterreichSozialversicherungsnummer.compact(value)
                _ = OsterreichSozialversicherungsnummer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = OsterreichSozialversicherungsnummer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = OsterreichSozialversicherungsnummer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = OsterreichSozialversicherungsnummer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = OsterreichSozialversicherungsnummer.validate("§237 010180")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("0237010180", .structure)
    }
}
