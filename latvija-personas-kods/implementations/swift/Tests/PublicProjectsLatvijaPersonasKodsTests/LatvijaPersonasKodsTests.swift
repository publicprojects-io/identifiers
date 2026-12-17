import Foundation
import XCTest
import PublicProjectsLatvijaPersonasKods

final class LatvijaPersonasKodsTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("161175-19997", nil),
        ("32123456789", nil),
        ("161175-19998", .checksum),
        ("311175-19997", .date),
        ("161175-39997", .structure),
        ("161175-1999", .length),
        ("161175-1999x", .characters),
        ("32009999999", nil),
        ("290200-20017", nil),
        ("290200-00017", .date),
        ("§61175-19997", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(LatvijaPersonasKods.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("161175-19997", nil)
        XCTAssertTrue(LatvijaPersonasKods.isValid("161175-19997"))
        let id = try LatvijaPersonasKods.parse("161175-19997")
        sameBytes(id.value, LatvijaPersonasKods.compact("161175-19997"))
        sameBytes(id.value, "16117519997")
        sameBytes(id.description, id.value)
        XCTAssertEqual(LatvijaPersonasKods("161175-19997"), id)
        XCTAssertEqual(LatvijaPersonasKods(id.description), id)
        XCTAssertEqual(try LatvijaPersonasKods.parse(LatvijaPersonasKods.compact("161175-19997")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try LatvijaPersonasKods.parse(LatvijaPersonasKods.compact("161175-19997"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"16117519997\"]")
        XCTAssertEqual(try JSONDecoder().decode([LatvijaPersonasKods].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([LatvijaPersonasKods].self, from: Data("[\"§61175-19997\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(LatvijaPersonasKods.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(LatvijaPersonasKods(value) == nil, want != nil)
            do {
                let id = try LatvijaPersonasKods.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, LatvijaPersonasKods.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = LatvijaPersonasKods.compact(value)
            sameBytes(LatvijaPersonasKods.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("161175-19997".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = LatvijaPersonasKods.validate(value)
                _ = LatvijaPersonasKods.compact(value)
                _ = LatvijaPersonasKods(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = LatvijaPersonasKods.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = LatvijaPersonasKods.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = LatvijaPersonasKods.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = LatvijaPersonasKods.validate("§61175-19997")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksModernPrefixAndLegacyCentury() {
        expect("32009999999", nil)
        expect("290200-20017", nil)
        expect("290200-00017", .date)
        expect("161175-39997", .structure)
        expect("161175-19998", .checksum)
    }
}
