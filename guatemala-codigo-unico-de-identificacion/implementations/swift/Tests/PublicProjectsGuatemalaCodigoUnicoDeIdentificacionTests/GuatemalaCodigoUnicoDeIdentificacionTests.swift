import Foundation
import XCTest
import PublicProjectsGuatemalaCodigoUnicoDeIdentificacion

final class GuatemalaCodigoUnicoDeIdentificacionTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("2643 13860 0101", nil),
        ("2643138602301", .structure),
        ("2643138600118", .structure),
        ("2643138600117", nil),
        ("264313860010", .length),
        ("§643 13860 0101", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(GuatemalaCodigoUnicoDeIdentificacion.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("2643 13860 0101", nil)
        XCTAssertTrue(GuatemalaCodigoUnicoDeIdentificacion.isValid("2643 13860 0101"))
        let id = try GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101")
        sameBytes(id.value, GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101"))
        sameBytes(id.value, "2643138600101")
        sameBytes(id.description, id.value)
        XCTAssertEqual(GuatemalaCodigoUnicoDeIdentificacion("2643 13860 0101"), id)
        XCTAssertEqual(GuatemalaCodigoUnicoDeIdentificacion(id.description), id)
        XCTAssertEqual(try GuatemalaCodigoUnicoDeIdentificacion.parse(GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try GuatemalaCodigoUnicoDeIdentificacion.parse(GuatemalaCodigoUnicoDeIdentificacion.compact("2643 13860 0101"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"2643138600101\"]")
        XCTAssertEqual(try JSONDecoder().decode([GuatemalaCodigoUnicoDeIdentificacion].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([GuatemalaCodigoUnicoDeIdentificacion].self, from: Data("[\"§643 13860 0101\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(GuatemalaCodigoUnicoDeIdentificacion.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(GuatemalaCodigoUnicoDeIdentificacion(value) == nil, want != nil)
            do {
                let id = try GuatemalaCodigoUnicoDeIdentificacion.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, GuatemalaCodigoUnicoDeIdentificacion.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = GuatemalaCodigoUnicoDeIdentificacion.compact(value)
            sameBytes(GuatemalaCodigoUnicoDeIdentificacion.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("2643 13860 0101".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = GuatemalaCodigoUnicoDeIdentificacion.validate(value)
                _ = GuatemalaCodigoUnicoDeIdentificacion.compact(value)
                _ = GuatemalaCodigoUnicoDeIdentificacion(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = GuatemalaCodigoUnicoDeIdentificacion.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = GuatemalaCodigoUnicoDeIdentificacion.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = GuatemalaCodigoUnicoDeIdentificacion.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = GuatemalaCodigoUnicoDeIdentificacion.validate("§643 13860 0101")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksDepartmentAndMunicipality() {
        // Department 23 does not exist.
        expect("2643138602301", .structure)
        // Department 01 has only 17 municipalities, so 18 is out of range.
        expect("2643138600118", .structure)
        // Municipality 17, the last one in department 01, is accepted.
        expect("2643138600117", nil)
    }

    func testCoversWorkedCases() {
        expect("264313860010", .length)
    }
}
