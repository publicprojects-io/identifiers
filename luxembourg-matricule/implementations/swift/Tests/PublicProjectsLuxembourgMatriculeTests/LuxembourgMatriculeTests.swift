import Foundation
import XCTest
import PublicProjectsLuxembourgMatricule

final class LuxembourgMatriculeTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1893 1201 05732", nil),
        ("1893120105742", .checksum),
        ("1893120105733", .checksum),
        ("1893130105732", .date),
        ("189312010573", .length),
        ("§893 1201 05732", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(LuxembourgMatricule.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1893 1201 05732", nil)
        XCTAssertTrue(LuxembourgMatricule.isValid("1893 1201 05732"))
        let id = try LuxembourgMatricule.parse("1893 1201 05732")
        sameBytes(id.value, LuxembourgMatricule.compact("1893 1201 05732"))
        sameBytes(id.value, "1893120105732")
        sameBytes(id.description, id.value)
        XCTAssertEqual(LuxembourgMatricule("1893 1201 05732"), id)
        XCTAssertEqual(LuxembourgMatricule(id.description), id)
        XCTAssertEqual(try LuxembourgMatricule.parse(LuxembourgMatricule.compact("1893 1201 05732")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try LuxembourgMatricule.parse(LuxembourgMatricule.compact("1893 1201 05732"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1893120105732\"]")
        XCTAssertEqual(try JSONDecoder().decode([LuxembourgMatricule].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([LuxembourgMatricule].self, from: Data("[\"§893 1201 05732\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(LuxembourgMatricule.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(LuxembourgMatricule(value) == nil, want != nil)
            do {
                let id = try LuxembourgMatricule.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, LuxembourgMatricule.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = LuxembourgMatricule.compact(value)
            sameBytes(LuxembourgMatricule.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1893 1201 05732".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = LuxembourgMatricule.validate(value)
                _ = LuxembourgMatricule.compact(value)
                _ = LuxembourgMatricule(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = LuxembourgMatricule.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = LuxembourgMatricule.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = LuxembourgMatricule.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = LuxembourgMatricule.validate("§893 1201 05732")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testRejectsEachCheckDigit() {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        expect("1893120105742", .checksum)
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        expect("1893120105733", .checksum)
        // Month 13 does not exist, so the date rule fires before either check digit.
        expect("1893130105732", .date)
    }

    func testCoversWorkedCases() {
        expect("189312010573", .length)
    }
}
