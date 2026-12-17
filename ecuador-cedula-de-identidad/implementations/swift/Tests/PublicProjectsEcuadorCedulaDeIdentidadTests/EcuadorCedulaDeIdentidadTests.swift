import Foundation
import XCTest
import PublicProjectsEcuadorCedulaDeIdentidad

final class EcuadorCedulaDeIdentidadTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1710034065", nil),
        ("1710034066", .checksum),
        ("9910034065", .structure),
        ("1760034065", .structure),
        ("171003406", .length),
        ("171003406x", .characters),
        ("3010034068", nil),
        ("2510034065", .structure),
        ("§710034065", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(EcuadorCedulaDeIdentidad.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1710034065", nil)
        XCTAssertTrue(EcuadorCedulaDeIdentidad.isValid("1710034065"))
        let id = try EcuadorCedulaDeIdentidad.parse("1710034065")
        sameBytes(id.value, EcuadorCedulaDeIdentidad.compact("1710034065"))
        sameBytes(id.value, "1710034065")
        sameBytes(id.description, id.value)
        XCTAssertEqual(EcuadorCedulaDeIdentidad("1710034065"), id)
        XCTAssertEqual(EcuadorCedulaDeIdentidad(id.description), id)
        XCTAssertEqual(try EcuadorCedulaDeIdentidad.parse(EcuadorCedulaDeIdentidad.compact("1710034065")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try EcuadorCedulaDeIdentidad.parse(EcuadorCedulaDeIdentidad.compact("1710034065"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1710034065\"]")
        XCTAssertEqual(try JSONDecoder().decode([EcuadorCedulaDeIdentidad].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([EcuadorCedulaDeIdentidad].self, from: Data("[\"§710034065\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(EcuadorCedulaDeIdentidad.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(EcuadorCedulaDeIdentidad(value) == nil, want != nil)
            do {
                let id = try EcuadorCedulaDeIdentidad.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, EcuadorCedulaDeIdentidad.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = EcuadorCedulaDeIdentidad.compact(value)
            sameBytes(EcuadorCedulaDeIdentidad.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1710034065".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = EcuadorCedulaDeIdentidad.validate(value)
                _ = EcuadorCedulaDeIdentidad.compact(value)
                _ = EcuadorCedulaDeIdentidad(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = EcuadorCedulaDeIdentidad.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = EcuadorCedulaDeIdentidad.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = EcuadorCedulaDeIdentidad.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = EcuadorCedulaDeIdentidad.validate("§710034065")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksProvinceAbroadAndPersonDigit() {
        expect("1710034065", nil)
        expect("3010034068", nil)
        expect("2510034065", .structure)
        expect("1760034065", .structure)
        expect("1710034066", .checksum)
    }
}
