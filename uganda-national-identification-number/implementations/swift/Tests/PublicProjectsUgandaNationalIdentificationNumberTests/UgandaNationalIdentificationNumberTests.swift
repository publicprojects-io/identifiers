import Foundation
import XCTest
import PublicProjectsUgandaNationalIdentificationNumber

final class UgandaNationalIdentificationNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("CM90123456ABCD", nil),
        ("CM90123456ABC", .length),
        ("C190123456ABCD", .structure),
        ("CM9012345AABCD", .structure),
        ("CF85012345678X", nil),
        ("§M90123456ABCD", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(UgandaNationalIdentificationNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("CM90123456ABCD", nil)
        XCTAssertTrue(UgandaNationalIdentificationNumber.isValid("CM90123456ABCD"))
        let id = try UgandaNationalIdentificationNumber.parse("CM90123456ABCD")
        sameBytes(id.value, UgandaNationalIdentificationNumber.compact("CM90123456ABCD"))
        sameBytes(id.value, "CM90123456ABCD")
        sameBytes(id.description, id.value)
        XCTAssertEqual(UgandaNationalIdentificationNumber("CM90123456ABCD"), id)
        XCTAssertEqual(UgandaNationalIdentificationNumber(id.description), id)
        XCTAssertEqual(try UgandaNationalIdentificationNumber.parse(UgandaNationalIdentificationNumber.compact("CM90123456ABCD")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try UgandaNationalIdentificationNumber.parse(UgandaNationalIdentificationNumber.compact("CM90123456ABCD"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"CM90123456ABCD\"]")
        XCTAssertEqual(try JSONDecoder().decode([UgandaNationalIdentificationNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([UgandaNationalIdentificationNumber].self, from: Data("[\"§M90123456ABCD\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(UgandaNationalIdentificationNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(UgandaNationalIdentificationNumber(value) == nil, want != nil)
            do {
                let id = try UgandaNationalIdentificationNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, UgandaNationalIdentificationNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = UgandaNationalIdentificationNumber.compact(value)
            sameBytes(UgandaNationalIdentificationNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("CM90123456ABCD".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = UgandaNationalIdentificationNumber.validate(value)
                _ = UgandaNationalIdentificationNumber.compact(value)
                _ = UgandaNationalIdentificationNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = UgandaNationalIdentificationNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = UgandaNationalIdentificationNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = UgandaNationalIdentificationNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = UgandaNationalIdentificationNumber.validate("§M90123456ABCD")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("CM90123456ABC", .length)
        expect("C190123456ABCD", .structure)
        expect("CM9012345AABCD", .structure)
        expect("CF85012345678X", nil)
    }
}
