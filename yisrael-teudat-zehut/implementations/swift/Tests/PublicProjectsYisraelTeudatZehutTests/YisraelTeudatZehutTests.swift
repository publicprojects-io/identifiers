import Foundation
import XCTest
import PublicProjectsYisraelTeudatZehut

final class YisraelTeudatZehutTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("000000018", nil),
        ("123456782", nil),
        ("123456783", .checksum),
        ("18", .length),
        ("12345678x", .characters),
        ("000000019", .checksum),
        ("§00000018", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(YisraelTeudatZehut.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("000000018", nil)
        XCTAssertTrue(YisraelTeudatZehut.isValid("000000018"))
        let id = try YisraelTeudatZehut.parse("000000018")
        sameBytes(id.value, YisraelTeudatZehut.compact("000000018"))
        sameBytes(id.value, "000000018")
        sameBytes(id.description, id.value)
        XCTAssertEqual(YisraelTeudatZehut("000000018"), id)
        XCTAssertEqual(YisraelTeudatZehut(id.description), id)
        XCTAssertEqual(try YisraelTeudatZehut.parse(YisraelTeudatZehut.compact("000000018")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try YisraelTeudatZehut.parse(YisraelTeudatZehut.compact("000000018"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"000000018\"]")
        XCTAssertEqual(try JSONDecoder().decode([YisraelTeudatZehut].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([YisraelTeudatZehut].self, from: Data("[\"§00000018\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(YisraelTeudatZehut.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(YisraelTeudatZehut(value) == nil, want != nil)
            do {
                let id = try YisraelTeudatZehut.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, YisraelTeudatZehut.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = YisraelTeudatZehut.compact(value)
            sameBytes(YisraelTeudatZehut.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("000000018".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = YisraelTeudatZehut.validate(value)
                _ = YisraelTeudatZehut.compact(value)
                _ = YisraelTeudatZehut(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = YisraelTeudatZehut.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = YisraelTeudatZehut.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = YisraelTeudatZehut.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = YisraelTeudatZehut.validate("§00000018")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksNineDigitsAndLuhn() {
        expect("000000018", nil)
        expect("18", .length)
        expect("000000019", .checksum)
    }
}
