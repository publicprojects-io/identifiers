import Foundation
import XCTest
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

final class ArgentinaCodigoUnicoDeIdentificacionLaboralTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("20-12345678-6", nil),
        ("2012345678", .length),
        ("00123456786", .structure),
        ("30123456786", .checksum),
        ("§0-12345678-6", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("20-12345678-6", nil)
        XCTAssertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid("20-12345678-6"))
        let id = try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6")
        sameBytes(id.value, ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"))
        sameBytes(id.value, "20123456786")
        sameBytes(id.description, id.value)
        XCTAssertEqual(ArgentinaCodigoUnicoDeIdentificacionLaboral("20-12345678-6"), id)
        XCTAssertEqual(ArgentinaCodigoUnicoDeIdentificacionLaboral(id.description), id)
        XCTAssertEqual(try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"20123456786\"]")
        XCTAssertEqual(try JSONDecoder().decode([ArgentinaCodigoUnicoDeIdentificacionLaboral].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([ArgentinaCodigoUnicoDeIdentificacionLaboral].self, from: Data("[\"§0-12345678-6\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(ArgentinaCodigoUnicoDeIdentificacionLaboral(value) == nil, want != nil)
            do {
                let id = try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(value)
            sameBytes(ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("20-12345678-6".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value)
                _ = ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(value)
                _ = ArgentinaCodigoUnicoDeIdentificacionLaboral(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("2012345678", .length)
        expect("00123456786", .structure)
        expect("30123456786", .checksum)
    }
}
