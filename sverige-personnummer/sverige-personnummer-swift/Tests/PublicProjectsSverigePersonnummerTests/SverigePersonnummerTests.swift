import Foundation
import XCTest
import PublicProjectsSverigePersonnummer

final class SverigePersonnummerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("811218-9876", nil),
        ("811228-9874", nil),
        ("19811228-9874", nil),
        ("198112289874", nil),
        ("198102909874", .date),
        ("811228-9875", .checksum),
        ("19810230-9874", .date),
        ("811228-987", .length),
        ("81122x-9874", .characters),
        ("811218+9876", nil),
        ("811278-9873", nil),
        ("20000229-2399", nil),
        ("19000229-2399", .date),
        ("19811218-9877", .checksum),
        ("§11218-9876", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SverigePersonnummer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("811218-9876", nil)
        XCTAssertTrue(SverigePersonnummer.isValid("811218-9876"))
        let id = try SverigePersonnummer.parse("811218-9876")
        sameBytes(id.value, SverigePersonnummer.compact("811218-9876"))
        sameBytes(id.value, "8112189876")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SverigePersonnummer("811218-9876"), id)
        XCTAssertEqual(SverigePersonnummer(id.description), id)
        XCTAssertEqual(try SverigePersonnummer.parse(SverigePersonnummer.compact("811218-9876")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SverigePersonnummer.parse(SverigePersonnummer.compact("811218-9876"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"8112189876\"]")
        XCTAssertEqual(try JSONDecoder().decode([SverigePersonnummer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SverigePersonnummer].self, from: Data("[\"§11218-9876\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SverigePersonnummer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SverigePersonnummer(value) == nil, want != nil)
            do {
                let id = try SverigePersonnummer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SverigePersonnummer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SverigePersonnummer.compact(value)
            sameBytes(SverigePersonnummer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("811218-9876".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SverigePersonnummer.validate(value)
                _ = SverigePersonnummer.compact(value)
                _ = SverigePersonnummer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SverigePersonnummer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SverigePersonnummer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SverigePersonnummer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SverigePersonnummer.validate("§11218-9876")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksPlusCoordinationAndLeapYears() {
        expect("811218+9876", nil)
        expect("811278-9873", nil)
        expect("20000229-2399", nil)
        expect("19000229-2399", .date)
        expect("19811218-9877", .checksum)
    }
}
