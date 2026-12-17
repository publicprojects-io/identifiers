import Foundation
import XCTest
import PublicProjectsIndonesiaNomorIndukKependudukan

final class IndonesiaNomorIndukKependudukanTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("3171 0145 0180 0001", nil),
        ("3171010110800001", nil),
        ("3171015110800001", nil),
        ("3171013110800001", nil),
        ("3171011113800001", .date),
        ("317101011080000", .length),
        ("0071014501800001", .structure),
        ("§171 0145 0180 0001", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(IndonesiaNomorIndukKependudukan.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("3171 0145 0180 0001", nil)
        XCTAssertTrue(IndonesiaNomorIndukKependudukan.isValid("3171 0145 0180 0001"))
        let id = try IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001")
        sameBytes(id.value, IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001"))
        sameBytes(id.value, "3171014501800001")
        sameBytes(id.description, id.value)
        XCTAssertEqual(IndonesiaNomorIndukKependudukan("3171 0145 0180 0001"), id)
        XCTAssertEqual(IndonesiaNomorIndukKependudukan(id.description), id)
        XCTAssertEqual(try IndonesiaNomorIndukKependudukan.parse(IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try IndonesiaNomorIndukKependudukan.parse(IndonesiaNomorIndukKependudukan.compact("3171 0145 0180 0001"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"3171014501800001\"]")
        XCTAssertEqual(try JSONDecoder().decode([IndonesiaNomorIndukKependudukan].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([IndonesiaNomorIndukKependudukan].self, from: Data("[\"§171 0145 0180 0001\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(IndonesiaNomorIndukKependudukan.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(IndonesiaNomorIndukKependudukan(value) == nil, want != nil)
            do {
                let id = try IndonesiaNomorIndukKependudukan.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, IndonesiaNomorIndukKependudukan.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = IndonesiaNomorIndukKependudukan.compact(value)
            sameBytes(IndonesiaNomorIndukKependudukan.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("3171 0145 0180 0001".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = IndonesiaNomorIndukKependudukan.validate(value)
                _ = IndonesiaNomorIndukKependudukan.compact(value)
                _ = IndonesiaNomorIndukKependudukan(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = IndonesiaNomorIndukKependudukan.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = IndonesiaNomorIndukKependudukan.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = IndonesiaNomorIndukKependudukan.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = IndonesiaNomorIndukKependudukan.validate("§171 0145 0180 0001")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("0071014501800001", .structure)
    }
}
