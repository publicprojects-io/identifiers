import Foundation
import XCTest
import PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion

final class MexicoClaveUnicaDeRegistroDePoblacionTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("GODE561231HDFRRN00", nil),
        ("HEGG560427MVZRRL04", nil),
        ("GODE561231HDFRRN0", .length),
        ("0ODE561231HDFRRN00", .structure),
        ("GODE560231HDFRRN00", .date),
        ("AODE561231HDFRRN00", .checksum),
        ("GODE560229XDFRRN04", nil),
        ("GODE561231ÑDFRRN00", .structure),
        ("GODE561231ZDFRRN00", .structure),
        ("§ODE561231HDFRRN00", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(MexicoClaveUnicaDeRegistroDePoblacion.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("GODE561231HDFRRN00", nil)
        XCTAssertTrue(MexicoClaveUnicaDeRegistroDePoblacion.isValid("GODE561231HDFRRN00"))
        let id = try MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00")
        sameBytes(id.value, MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00"))
        sameBytes(id.value, "GODE561231HDFRRN00")
        sameBytes(id.description, id.value)
        XCTAssertEqual(MexicoClaveUnicaDeRegistroDePoblacion("GODE561231HDFRRN00"), id)
        XCTAssertEqual(MexicoClaveUnicaDeRegistroDePoblacion(id.description), id)
        XCTAssertEqual(try MexicoClaveUnicaDeRegistroDePoblacion.parse(MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try MexicoClaveUnicaDeRegistroDePoblacion.parse(MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"GODE561231HDFRRN00\"]")
        XCTAssertEqual(try JSONDecoder().decode([MexicoClaveUnicaDeRegistroDePoblacion].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([MexicoClaveUnicaDeRegistroDePoblacion].self, from: Data("[\"§ODE561231HDFRRN00\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(MexicoClaveUnicaDeRegistroDePoblacion.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(MexicoClaveUnicaDeRegistroDePoblacion(value) == nil, want != nil)
            do {
                let id = try MexicoClaveUnicaDeRegistroDePoblacion.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, MexicoClaveUnicaDeRegistroDePoblacion.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = MexicoClaveUnicaDeRegistroDePoblacion.compact(value)
            sameBytes(MexicoClaveUnicaDeRegistroDePoblacion.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("GODE561231HDFRRN00".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = MexicoClaveUnicaDeRegistroDePoblacion.validate(value)
                _ = MexicoClaveUnicaDeRegistroDePoblacion.compact(value)
                _ = MexicoClaveUnicaDeRegistroDePoblacion(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = MexicoClaveUnicaDeRegistroDePoblacion.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = MexicoClaveUnicaDeRegistroDePoblacion.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = MexicoClaveUnicaDeRegistroDePoblacion.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("GODE561231HDFRRN0", .length)
        expect("0ODE561231HDFRRN00", .structure)
        expect("GODE560231HDFRRN00", .date)
        expect("AODE561231HDFRRN00", .checksum)
    }

    func testChecksSexLetterAndEnye() {
        expect("GODE560229XDFRRN04", nil)
        expect("GODE561231\u{00d1}DFRRN00", .structure)
        expect("GODE561231ZDFRRN00", .structure)
    }
}
