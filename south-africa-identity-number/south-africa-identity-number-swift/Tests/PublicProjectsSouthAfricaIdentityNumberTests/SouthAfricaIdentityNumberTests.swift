import Foundation
import XCTest
import PublicProjectsSouthAfricaIdentityNumber

final class SouthAfricaIdentityNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("8001015009087", nil),
        ("8001015009086", .checksum),
        ("8013015009087", .date),
        ("800101500908", .length),
        ("800101500908x", .characters),
        ("8001015009287", .structure),
        ("§001015009087", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SouthAfricaIdentityNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("8001015009087", nil)
        XCTAssertTrue(SouthAfricaIdentityNumber.isValid("8001015009087"))
        let id = try SouthAfricaIdentityNumber.parse("8001015009087")
        sameBytes(id.value, SouthAfricaIdentityNumber.compact("8001015009087"))
        sameBytes(id.value, "8001015009087")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SouthAfricaIdentityNumber("8001015009087"), id)
        XCTAssertEqual(SouthAfricaIdentityNumber(id.description), id)
        XCTAssertEqual(try SouthAfricaIdentityNumber.parse(SouthAfricaIdentityNumber.compact("8001015009087")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SouthAfricaIdentityNumber.parse(SouthAfricaIdentityNumber.compact("8001015009087"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"8001015009087\"]")
        XCTAssertEqual(try JSONDecoder().decode([SouthAfricaIdentityNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SouthAfricaIdentityNumber].self, from: Data("[\"§001015009087\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SouthAfricaIdentityNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SouthAfricaIdentityNumber(value) == nil, want != nil)
            do {
                let id = try SouthAfricaIdentityNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SouthAfricaIdentityNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SouthAfricaIdentityNumber.compact(value)
            sameBytes(SouthAfricaIdentityNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("8001015009087".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SouthAfricaIdentityNumber.validate(value)
                _ = SouthAfricaIdentityNumber.compact(value)
                _ = SouthAfricaIdentityNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SouthAfricaIdentityNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SouthAfricaIdentityNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SouthAfricaIdentityNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SouthAfricaIdentityNumber.validate("§001015009087")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("8001015009287", .structure)
    }
}
