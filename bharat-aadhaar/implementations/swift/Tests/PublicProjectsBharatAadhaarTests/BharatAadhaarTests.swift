import Foundation
import XCTest
import PublicProjectsBharatAadhaar

final class BharatAadhaarTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("2341 2341 2346", nil),
        ("2345678901", .length),
        ("23456789012x", .characters),
        ("1341 2341 2346", .structure),
        ("2341 2341 2345", .checksum),
        ("§341 2341 2346", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(BharatAadhaar.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("2341 2341 2346", nil)
        XCTAssertTrue(BharatAadhaar.isValid("2341 2341 2346"))
        let id = try BharatAadhaar.parse("2341 2341 2346")
        sameBytes(id.value, BharatAadhaar.compact("2341 2341 2346"))
        sameBytes(id.value, "234123412346")
        sameBytes(id.description, id.value)
        XCTAssertEqual(BharatAadhaar("2341 2341 2346"), id)
        XCTAssertEqual(BharatAadhaar(id.description), id)
        XCTAssertEqual(try BharatAadhaar.parse(BharatAadhaar.compact("2341 2341 2346")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try BharatAadhaar.parse(BharatAadhaar.compact("2341 2341 2346"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"234123412346\"]")
        XCTAssertEqual(try JSONDecoder().decode([BharatAadhaar].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([BharatAadhaar].self, from: Data("[\"§341 2341 2346\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(BharatAadhaar.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(BharatAadhaar(value) == nil, want != nil)
            do {
                let id = try BharatAadhaar.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, BharatAadhaar.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = BharatAadhaar.compact(value)
            sameBytes(BharatAadhaar.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("2341 2341 2346".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = BharatAadhaar.validate(value)
                _ = BharatAadhaar.compact(value)
                _ = BharatAadhaar(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = BharatAadhaar.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = BharatAadhaar.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = BharatAadhaar.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = BharatAadhaar.validate("§341 2341 2346")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testRejectsALeadingOneAndAWrongCheck() {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        expect("1341 2341 2346", .structure)
        // The example number with its last digit changed fails the Verhoeff check.
        expect("2341 2341 2345", .checksum)
    }
}
