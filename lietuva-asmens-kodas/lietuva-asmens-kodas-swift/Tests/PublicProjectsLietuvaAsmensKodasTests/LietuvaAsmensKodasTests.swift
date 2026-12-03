import Foundation
import XCTest
import PublicProjectsLietuvaAsmensKodas

final class LietuvaAsmensKodasTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("33309240064", nil),
        ("39001010841", nil),
        ("39001010590", nil),
        ("3900101000", .length),
        ("3900101000x", .characters),
        ("03309240064", .structure),
        ("33319240064", .date),
        ("13309240064", .checksum),
        ("§3309240064", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(LietuvaAsmensKodas.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("33309240064", nil)
        XCTAssertTrue(LietuvaAsmensKodas.isValid("33309240064"))
        let id = try LietuvaAsmensKodas.parse("33309240064")
        sameBytes(id.value, LietuvaAsmensKodas.compact("33309240064"))
        sameBytes(id.value, "33309240064")
        sameBytes(id.description, id.value)
        XCTAssertEqual(LietuvaAsmensKodas("33309240064"), id)
        XCTAssertEqual(LietuvaAsmensKodas(id.description), id)
        XCTAssertEqual(try LietuvaAsmensKodas.parse(LietuvaAsmensKodas.compact("33309240064")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try LietuvaAsmensKodas.parse(LietuvaAsmensKodas.compact("33309240064"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"33309240064\"]")
        XCTAssertEqual(try JSONDecoder().decode([LietuvaAsmensKodas].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([LietuvaAsmensKodas].self, from: Data("[\"§3309240064\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(LietuvaAsmensKodas.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(LietuvaAsmensKodas(value) == nil, want != nil)
            do {
                let id = try LietuvaAsmensKodas.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, LietuvaAsmensKodas.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = LietuvaAsmensKodas.compact(value)
            sameBytes(LietuvaAsmensKodas.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("33309240064".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = LietuvaAsmensKodas.validate(value)
                _ = LietuvaAsmensKodas.compact(value)
                _ = LietuvaAsmensKodas(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = LietuvaAsmensKodas.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = LietuvaAsmensKodas.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = LietuvaAsmensKodas.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = LietuvaAsmensKodas.validate("§3309240064")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("03309240064", .structure)
        expect("33319240064", .date)
        expect("13309240064", .checksum)
    }
}
