import Foundation
import XCTest
import PublicProjectsBharatPermanentAccountNumber

final class BharatPermanentAccountNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("ABCPE1234F", nil),
        ("ABCPE1234", .length),
        ("ABCPE12345", .structure),
        ("ABCXE1234F", .structure),
        ("ABCPE0000F", .structure),
        ("ABCCE1234F", nil),
        ("§BCPE1234F", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(BharatPermanentAccountNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("ABCPE1234F", nil)
        XCTAssertTrue(BharatPermanentAccountNumber.isValid("ABCPE1234F"))
        let id = try BharatPermanentAccountNumber.parse("ABCPE1234F")
        sameBytes(id.value, BharatPermanentAccountNumber.compact("ABCPE1234F"))
        sameBytes(id.value, "ABCPE1234F")
        sameBytes(id.description, id.value)
        XCTAssertEqual(BharatPermanentAccountNumber("ABCPE1234F"), id)
        XCTAssertEqual(BharatPermanentAccountNumber(id.description), id)
        XCTAssertEqual(try BharatPermanentAccountNumber.parse(BharatPermanentAccountNumber.compact("ABCPE1234F")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try BharatPermanentAccountNumber.parse(BharatPermanentAccountNumber.compact("ABCPE1234F"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"ABCPE1234F\"]")
        XCTAssertEqual(try JSONDecoder().decode([BharatPermanentAccountNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([BharatPermanentAccountNumber].self, from: Data("[\"§BCPE1234F\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(BharatPermanentAccountNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(BharatPermanentAccountNumber(value) == nil, want != nil)
            do {
                let id = try BharatPermanentAccountNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, BharatPermanentAccountNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = BharatPermanentAccountNumber.compact(value)
            sameBytes(BharatPermanentAccountNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("ABCPE1234F".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = BharatPermanentAccountNumber.validate(value)
                _ = BharatPermanentAccountNumber.compact(value)
                _ = BharatPermanentAccountNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = BharatPermanentAccountNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = BharatPermanentAccountNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = BharatPermanentAccountNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = BharatPermanentAccountNumber.validate("§BCPE1234F")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("ABCPE1234", .length)
        expect("ABCPE12345", .structure)
        expect("ABCXE1234F", .structure)
        expect("ABCPE0000F", .structure)
        expect("ABCCE1234F", nil)
    }
}
