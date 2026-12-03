import Foundation
import XCTest
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

final class PortugalNumeroDeIdentificacaoFiscalTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("123456789", nil),
        ("123456788", .checksum),
        ("12345678", .length),
        ("12345678x", .characters),
        ("200000080", nil),
        ("200000020", nil),
        ("123456780", .checksum),
        ("§23456789", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PortugalNumeroDeIdentificacaoFiscal.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("123456789", nil)
        XCTAssertTrue(PortugalNumeroDeIdentificacaoFiscal.isValid("123456789"))
        let id = try PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
        sameBytes(id.value, PortugalNumeroDeIdentificacaoFiscal.compact("123456789"))
        sameBytes(id.value, "123456789")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PortugalNumeroDeIdentificacaoFiscal("123456789"), id)
        XCTAssertEqual(PortugalNumeroDeIdentificacaoFiscal(id.description), id)
        XCTAssertEqual(try PortugalNumeroDeIdentificacaoFiscal.parse(PortugalNumeroDeIdentificacaoFiscal.compact("123456789")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PortugalNumeroDeIdentificacaoFiscal.parse(PortugalNumeroDeIdentificacaoFiscal.compact("123456789"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"123456789\"]")
        XCTAssertEqual(try JSONDecoder().decode([PortugalNumeroDeIdentificacaoFiscal].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PortugalNumeroDeIdentificacaoFiscal].self, from: Data("[\"§23456789\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PortugalNumeroDeIdentificacaoFiscal.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PortugalNumeroDeIdentificacaoFiscal(value) == nil, want != nil)
            do {
                let id = try PortugalNumeroDeIdentificacaoFiscal.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PortugalNumeroDeIdentificacaoFiscal.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PortugalNumeroDeIdentificacaoFiscal.compact(value)
            sameBytes(PortugalNumeroDeIdentificacaoFiscal.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("123456789".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PortugalNumeroDeIdentificacaoFiscal.validate(value)
                _ = PortugalNumeroDeIdentificacaoFiscal.compact(value)
                _ = PortugalNumeroDeIdentificacaoFiscal(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PortugalNumeroDeIdentificacaoFiscal.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PortugalNumeroDeIdentificacaoFiscal.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PortugalNumeroDeIdentificacaoFiscal.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PortugalNumeroDeIdentificacaoFiscal.validate("§23456789")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksTenAndElevenMapToZero() {
        expect("123456789", nil)
        expect("200000080", nil)
        expect("200000020", nil)
        expect("123456780", .checksum)
    }
}
