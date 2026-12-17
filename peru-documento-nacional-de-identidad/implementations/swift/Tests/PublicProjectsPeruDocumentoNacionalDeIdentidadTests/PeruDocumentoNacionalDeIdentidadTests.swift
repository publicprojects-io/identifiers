import Foundation
import XCTest
import PublicProjectsPeruDocumentoNacionalDeIdentidad

final class PeruDocumentoNacionalDeIdentidadTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("10117410-2", nil),
        ("10117410", nil),
        ("10117410-G", nil),
        ("10117410-3", .checksum),
        ("1011741020", .length),
        ("§0117410-2", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PeruDocumentoNacionalDeIdentidad.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("10117410-2", nil)
        XCTAssertTrue(PeruDocumentoNacionalDeIdentidad.isValid("10117410-2"))
        let id = try PeruDocumentoNacionalDeIdentidad.parse("10117410-2")
        sameBytes(id.value, PeruDocumentoNacionalDeIdentidad.compact("10117410-2"))
        sameBytes(id.value, "101174102")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PeruDocumentoNacionalDeIdentidad("10117410-2"), id)
        XCTAssertEqual(PeruDocumentoNacionalDeIdentidad(id.description), id)
        XCTAssertEqual(try PeruDocumentoNacionalDeIdentidad.parse(PeruDocumentoNacionalDeIdentidad.compact("10117410-2")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PeruDocumentoNacionalDeIdentidad.parse(PeruDocumentoNacionalDeIdentidad.compact("10117410-2"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"101174102\"]")
        XCTAssertEqual(try JSONDecoder().decode([PeruDocumentoNacionalDeIdentidad].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PeruDocumentoNacionalDeIdentidad].self, from: Data("[\"§0117410-2\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PeruDocumentoNacionalDeIdentidad.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PeruDocumentoNacionalDeIdentidad(value) == nil, want != nil)
            do {
                let id = try PeruDocumentoNacionalDeIdentidad.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PeruDocumentoNacionalDeIdentidad.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PeruDocumentoNacionalDeIdentidad.compact(value)
            sameBytes(PeruDocumentoNacionalDeIdentidad.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("10117410-2".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PeruDocumentoNacionalDeIdentidad.validate(value)
                _ = PeruDocumentoNacionalDeIdentidad.compact(value)
                _ = PeruDocumentoNacionalDeIdentidad(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PeruDocumentoNacionalDeIdentidad.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PeruDocumentoNacionalDeIdentidad.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PeruDocumentoNacionalDeIdentidad.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PeruDocumentoNacionalDeIdentidad.validate("§0117410-2")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testAcceptsWithOrWithoutTheCheckCharacter() {
        // The bare eight-digit number has no check to fail.
        expect("10117410", nil)
        // The letter form of the check character is accepted (G pairs with digit 2).
        expect("10117410-G", nil)
        // A wrong check digit is rejected.
        expect("10117410-3", .checksum)
    }

    func testCoversWorkedCases() {
        expect("1011741020", .length)
    }
}
