import Foundation
import XCTest
import PublicProjectsSlovenijaEmso

final class SlovenijaEmsoTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("0101006500006", nil),
        ("0101006500007", .checksum),
        ("3102006500006", .date),
        ("010100650000", .length),
        ("010100650000x", .characters),
        ("2902000500004", nil),
        ("0101006500030", nil),
        ("0101006500090", .checksum),
        ("2902900500004", .date),
        ("§101006500006", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SlovenijaEmso.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("0101006500006", nil)
        XCTAssertTrue(SlovenijaEmso.isValid("0101006500006"))
        let id = try SlovenijaEmso.parse("0101006500006")
        sameBytes(id.value, SlovenijaEmso.compact("0101006500006"))
        sameBytes(id.value, "0101006500006")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SlovenijaEmso("0101006500006"), id)
        XCTAssertEqual(SlovenijaEmso(id.description), id)
        XCTAssertEqual(try SlovenijaEmso.parse(SlovenijaEmso.compact("0101006500006")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SlovenijaEmso.parse(SlovenijaEmso.compact("0101006500006"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"0101006500006\"]")
        XCTAssertEqual(try JSONDecoder().decode([SlovenijaEmso].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SlovenijaEmso].self, from: Data("[\"§101006500006\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SlovenijaEmso.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SlovenijaEmso(value) == nil, want != nil)
            do {
                let id = try SlovenijaEmso.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SlovenijaEmso.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SlovenijaEmso.compact(value)
            sameBytes(SlovenijaEmso.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("0101006500006".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SlovenijaEmso.validate(value)
                _ = SlovenijaEmso.compact(value)
                _ = SlovenijaEmso(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SlovenijaEmso.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SlovenijaEmso.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SlovenijaEmso.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SlovenijaEmso.validate("§101006500006")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksMillenniumYearAndUnissuedTen() {
        expect("2902000500004", nil)
        expect("0101006500030", nil)
        expect("0101006500090", .checksum)
        expect("2902900500004", .date)
    }
}
