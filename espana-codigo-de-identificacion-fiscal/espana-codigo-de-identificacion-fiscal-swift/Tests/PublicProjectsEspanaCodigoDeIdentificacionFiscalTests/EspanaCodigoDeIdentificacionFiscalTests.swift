import Foundation
import XCTest
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

final class EspanaCodigoDeIdentificacionFiscalTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("12345678Z", nil),
        ("00000000T", nil),
        ("00000022E", nil),
        ("12345678A", .checksum),
        ("12345678U", .checksum),
        ("1234567Z", .length),
        ("12345678z", .characters),
        ("X2345678Z", .structure),
        ("99111222J", nil),
        ("99111222M", .checksum),
        ("§2345678Z", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(EspanaCodigoDeIdentificacionFiscal.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("12345678Z", nil)
        XCTAssertTrue(EspanaCodigoDeIdentificacionFiscal.isValid("12345678Z"))
        let id = try EspanaCodigoDeIdentificacionFiscal.parse("12345678Z")
        sameBytes(id.value, EspanaCodigoDeIdentificacionFiscal.compact("12345678Z"))
        sameBytes(id.value, "12345678Z")
        sameBytes(id.description, id.value)
        XCTAssertEqual(EspanaCodigoDeIdentificacionFiscal("12345678Z"), id)
        XCTAssertEqual(EspanaCodigoDeIdentificacionFiscal(id.description), id)
        XCTAssertEqual(try EspanaCodigoDeIdentificacionFiscal.parse(EspanaCodigoDeIdentificacionFiscal.compact("12345678Z")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try EspanaCodigoDeIdentificacionFiscal.parse(EspanaCodigoDeIdentificacionFiscal.compact("12345678Z"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"12345678Z\"]")
        XCTAssertEqual(try JSONDecoder().decode([EspanaCodigoDeIdentificacionFiscal].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([EspanaCodigoDeIdentificacionFiscal].self, from: Data("[\"§2345678Z\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(EspanaCodigoDeIdentificacionFiscal.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(EspanaCodigoDeIdentificacionFiscal(value) == nil, want != nil)
            do {
                let id = try EspanaCodigoDeIdentificacionFiscal.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, EspanaCodigoDeIdentificacionFiscal.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = EspanaCodigoDeIdentificacionFiscal.compact(value)
            sameBytes(EspanaCodigoDeIdentificacionFiscal.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("12345678Z".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = EspanaCodigoDeIdentificacionFiscal.validate(value)
                _ = EspanaCodigoDeIdentificacionFiscal.compact(value)
                _ = EspanaCodigoDeIdentificacionFiscal(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = EspanaCodigoDeIdentificacionFiscal.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = EspanaCodigoDeIdentificacionFiscal.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = EspanaCodigoDeIdentificacionFiscal.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("99111222J", nil)
        expect("99111222M", .checksum)
    }
}
