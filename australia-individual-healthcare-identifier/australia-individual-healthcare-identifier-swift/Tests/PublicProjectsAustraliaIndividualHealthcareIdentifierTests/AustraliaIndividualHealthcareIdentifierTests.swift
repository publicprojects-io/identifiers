import Foundation
import XCTest
import PublicProjectsAustraliaIndividualHealthcareIdentifier

final class AustraliaIndividualHealthcareIdentifierTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("8003 6087 6543 2109", nil),
        ("800360876543210", .length),
        ("0003608765432109", .structure),
        ("8003600765432109", .checksum),
        ("§003 6087 6543 2109", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(AustraliaIndividualHealthcareIdentifier.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("8003 6087 6543 2109", nil)
        XCTAssertTrue(AustraliaIndividualHealthcareIdentifier.isValid("8003 6087 6543 2109"))
        let id = try AustraliaIndividualHealthcareIdentifier.parse("8003 6087 6543 2109")
        sameBytes(id.value, AustraliaIndividualHealthcareIdentifier.compact("8003 6087 6543 2109"))
        sameBytes(id.value, "8003608765432109")
        sameBytes(id.description, id.value)
        XCTAssertEqual(AustraliaIndividualHealthcareIdentifier("8003 6087 6543 2109"), id)
        XCTAssertEqual(AustraliaIndividualHealthcareIdentifier(id.description), id)
        XCTAssertEqual(try AustraliaIndividualHealthcareIdentifier.parse(AustraliaIndividualHealthcareIdentifier.compact("8003 6087 6543 2109")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try AustraliaIndividualHealthcareIdentifier.parse(AustraliaIndividualHealthcareIdentifier.compact("8003 6087 6543 2109"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"8003608765432109\"]")
        XCTAssertEqual(try JSONDecoder().decode([AustraliaIndividualHealthcareIdentifier].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([AustraliaIndividualHealthcareIdentifier].self, from: Data("[\"§003 6087 6543 2109\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(AustraliaIndividualHealthcareIdentifier.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(AustraliaIndividualHealthcareIdentifier(value) == nil, want != nil)
            do {
                let id = try AustraliaIndividualHealthcareIdentifier.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, AustraliaIndividualHealthcareIdentifier.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = AustraliaIndividualHealthcareIdentifier.compact(value)
            sameBytes(AustraliaIndividualHealthcareIdentifier.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("8003 6087 6543 2109".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = AustraliaIndividualHealthcareIdentifier.validate(value)
                _ = AustraliaIndividualHealthcareIdentifier.compact(value)
                _ = AustraliaIndividualHealthcareIdentifier(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = AustraliaIndividualHealthcareIdentifier.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = AustraliaIndividualHealthcareIdentifier.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = AustraliaIndividualHealthcareIdentifier.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = AustraliaIndividualHealthcareIdentifier.validate("§003 6087 6543 2109")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("800360876543210", .length)
        expect("0003608765432109", .structure)
        expect("8003600765432109", .checksum)
    }
}
