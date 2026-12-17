import Foundation
import XCTest
import PublicProjectsSingaporeNationalRegistrationIdentityCard

final class SingaporeNationalRegistrationIdentityCardTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("S1234567D", nil),
        ("T1234567J", nil),
        ("F1234567N", nil),
        ("G1234567X", nil),
        ("S1234567", .length),
        ("01234567D", .structure),
        ("F1234567D", .checksum),
        ("§1234567D", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SingaporeNationalRegistrationIdentityCard.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("S1234567D", nil)
        XCTAssertTrue(SingaporeNationalRegistrationIdentityCard.isValid("S1234567D"))
        let id = try SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
        sameBytes(id.value, SingaporeNationalRegistrationIdentityCard.compact("S1234567D"))
        sameBytes(id.value, "S1234567D")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SingaporeNationalRegistrationIdentityCard("S1234567D"), id)
        XCTAssertEqual(SingaporeNationalRegistrationIdentityCard(id.description), id)
        XCTAssertEqual(try SingaporeNationalRegistrationIdentityCard.parse(SingaporeNationalRegistrationIdentityCard.compact("S1234567D")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SingaporeNationalRegistrationIdentityCard.parse(SingaporeNationalRegistrationIdentityCard.compact("S1234567D"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"S1234567D\"]")
        XCTAssertEqual(try JSONDecoder().decode([SingaporeNationalRegistrationIdentityCard].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SingaporeNationalRegistrationIdentityCard].self, from: Data("[\"§1234567D\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SingaporeNationalRegistrationIdentityCard.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SingaporeNationalRegistrationIdentityCard(value) == nil, want != nil)
            do {
                let id = try SingaporeNationalRegistrationIdentityCard.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SingaporeNationalRegistrationIdentityCard.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SingaporeNationalRegistrationIdentityCard.compact(value)
            sameBytes(SingaporeNationalRegistrationIdentityCard.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("S1234567D".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SingaporeNationalRegistrationIdentityCard.validate(value)
                _ = SingaporeNationalRegistrationIdentityCard.compact(value)
                _ = SingaporeNationalRegistrationIdentityCard(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SingaporeNationalRegistrationIdentityCard.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SingaporeNationalRegistrationIdentityCard.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SingaporeNationalRegistrationIdentityCard.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SingaporeNationalRegistrationIdentityCard.validate("§1234567D")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("S1234567", .length)
        expect("01234567D", .structure)
        expect("F1234567D", .checksum)
    }
}
