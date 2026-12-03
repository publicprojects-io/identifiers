import Foundation
import XCTest
import PublicProjectsCostaRicaCedulaDeIdentidad

final class CostaRicaCedulaDeIdentidadTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1-0613-0584", nil),
        ("1-613-584", nil),
        ("0106130584", nil),
        ("0006130584", .structure),
        ("10613058", .length),
        ("§-0613-0584", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(CostaRicaCedulaDeIdentidad.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1-0613-0584", nil)
        XCTAssertTrue(CostaRicaCedulaDeIdentidad.isValid("1-0613-0584"))
        let id = try CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
        sameBytes(id.value, CostaRicaCedulaDeIdentidad.compact("1-0613-0584"))
        sameBytes(id.value, "106130584")
        sameBytes(id.description, id.value)
        XCTAssertEqual(CostaRicaCedulaDeIdentidad("1-0613-0584"), id)
        XCTAssertEqual(CostaRicaCedulaDeIdentidad(id.description), id)
        XCTAssertEqual(try CostaRicaCedulaDeIdentidad.parse(CostaRicaCedulaDeIdentidad.compact("1-0613-0584")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try CostaRicaCedulaDeIdentidad.parse(CostaRicaCedulaDeIdentidad.compact("1-0613-0584"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"106130584\"]")
        XCTAssertEqual(try JSONDecoder().decode([CostaRicaCedulaDeIdentidad].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([CostaRicaCedulaDeIdentidad].self, from: Data("[\"§-0613-0584\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(CostaRicaCedulaDeIdentidad.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(CostaRicaCedulaDeIdentidad(value) == nil, want != nil)
            do {
                let id = try CostaRicaCedulaDeIdentidad.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, CostaRicaCedulaDeIdentidad.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = CostaRicaCedulaDeIdentidad.compact(value)
            sameBytes(CostaRicaCedulaDeIdentidad.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1-0613-0584".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = CostaRicaCedulaDeIdentidad.validate(value)
                _ = CostaRicaCedulaDeIdentidad.compact(value)
                _ = CostaRicaCedulaDeIdentidad(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = CostaRicaCedulaDeIdentidad.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = CostaRicaCedulaDeIdentidad.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = CostaRicaCedulaDeIdentidad.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = CostaRicaCedulaDeIdentidad.validate("§-0613-0584")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testReadsTheDashedForm() {
        // The dashed form with short parts is zero-padded to nine digits.
        sameBytes(CostaRicaCedulaDeIdentidad.compact("1-613-584"), "106130584")
        // That padded form is then accepted.
        expect("1-613-584", nil)
        // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
        sameBytes(CostaRicaCedulaDeIdentidad.compact("\u{a0}1-613-584\u{3000}"), "106130584")
        expect("\u{a0}1-613-584\u{3000}", nil)
        expect("\u{1c}1-613-584", .characters)
        // The ten-digit form with a leading zero is accepted.
        expect("0106130584", nil)
        // After the leading zero is dropped, province 0 remains, which does not exist.
        expect("0006130584", .structure)
    }

    func testCoversWorkedCases() {
        expect("10613058", .length)
    }
}
