import Foundation
import XCTest
import PublicProjectsEspanaTarjetaSanitariaIndividual

final class EspanaTarjetaSanitariaIndividualTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("BBBB12345678", nil),
        ("00000000000000000000", .length),
        ("§BBB12345678", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(EspanaTarjetaSanitariaIndividual.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("BBBB12345678", nil)
        XCTAssertTrue(EspanaTarjetaSanitariaIndividual.isValid("BBBB12345678"))
        let id = try EspanaTarjetaSanitariaIndividual.parse("BBBB12345678")
        sameBytes(id.value, EspanaTarjetaSanitariaIndividual.compact("BBBB12345678"))
        sameBytes(id.value, "BBBB12345678")
        sameBytes(id.description, id.value)
        XCTAssertEqual(EspanaTarjetaSanitariaIndividual("BBBB12345678"), id)
        XCTAssertEqual(EspanaTarjetaSanitariaIndividual(id.description), id)
        XCTAssertEqual(try EspanaTarjetaSanitariaIndividual.parse(EspanaTarjetaSanitariaIndividual.compact("BBBB12345678")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try EspanaTarjetaSanitariaIndividual.parse(EspanaTarjetaSanitariaIndividual.compact("BBBB12345678"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"BBBB12345678\"]")
        XCTAssertEqual(try JSONDecoder().decode([EspanaTarjetaSanitariaIndividual].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([EspanaTarjetaSanitariaIndividual].self, from: Data("[\"§BBB12345678\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(EspanaTarjetaSanitariaIndividual.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(EspanaTarjetaSanitariaIndividual(value) == nil, want != nil)
            do {
                let id = try EspanaTarjetaSanitariaIndividual.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, EspanaTarjetaSanitariaIndividual.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = EspanaTarjetaSanitariaIndividual.compact(value)
            sameBytes(EspanaTarjetaSanitariaIndividual.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("BBBB12345678".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = EspanaTarjetaSanitariaIndividual.validate(value)
                _ = EspanaTarjetaSanitariaIndividual.compact(value)
                _ = EspanaTarjetaSanitariaIndividual(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = EspanaTarjetaSanitariaIndividual.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = EspanaTarjetaSanitariaIndividual.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = EspanaTarjetaSanitariaIndividual.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = EspanaTarjetaSanitariaIndividual.validate("§BBB12345678")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("00000000000000000000", .length)
    }
}
