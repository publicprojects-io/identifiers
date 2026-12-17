import Foundation
import XCTest
import PublicProjectsPilipinasPhilsysCardNumber

final class PilipinasPhilsysCardNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1234-5678-9012-3456", nil),
        ("123456789012", .length),
        ("§234-5678-9012-3456", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PilipinasPhilsysCardNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1234-5678-9012-3456", nil)
        XCTAssertTrue(PilipinasPhilsysCardNumber.isValid("1234-5678-9012-3456"))
        let id = try PilipinasPhilsysCardNumber.parse("1234-5678-9012-3456")
        sameBytes(id.value, PilipinasPhilsysCardNumber.compact("1234-5678-9012-3456"))
        sameBytes(id.value, "1234567890123456")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PilipinasPhilsysCardNumber("1234-5678-9012-3456"), id)
        XCTAssertEqual(PilipinasPhilsysCardNumber(id.description), id)
        XCTAssertEqual(try PilipinasPhilsysCardNumber.parse(PilipinasPhilsysCardNumber.compact("1234-5678-9012-3456")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PilipinasPhilsysCardNumber.parse(PilipinasPhilsysCardNumber.compact("1234-5678-9012-3456"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1234567890123456\"]")
        XCTAssertEqual(try JSONDecoder().decode([PilipinasPhilsysCardNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PilipinasPhilsysCardNumber].self, from: Data("[\"§234-5678-9012-3456\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PilipinasPhilsysCardNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PilipinasPhilsysCardNumber(value) == nil, want != nil)
            do {
                let id = try PilipinasPhilsysCardNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PilipinasPhilsysCardNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PilipinasPhilsysCardNumber.compact(value)
            sameBytes(PilipinasPhilsysCardNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1234-5678-9012-3456".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PilipinasPhilsysCardNumber.validate(value)
                _ = PilipinasPhilsysCardNumber.compact(value)
                _ = PilipinasPhilsysCardNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PilipinasPhilsysCardNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PilipinasPhilsysCardNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PilipinasPhilsysCardNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PilipinasPhilsysCardNumber.validate("§234-5678-9012-3456")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("123456789012", .length)
    }
}
