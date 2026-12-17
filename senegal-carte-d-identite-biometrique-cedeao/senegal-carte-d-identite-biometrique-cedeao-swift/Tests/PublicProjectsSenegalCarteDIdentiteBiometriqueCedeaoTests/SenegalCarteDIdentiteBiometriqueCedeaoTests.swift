import Foundation
import XCTest
import PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao

final class SenegalCarteDIdentiteBiometriqueCedeaoTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1 01 19800115 12345 6", nil),
        ("1011980011512345", .length),
        ("30119800115123456", .structure),
        ("10119800230123456", .date),
        ("21420000229000011", nil),
        ("§ 01 19800115 12345 6", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SenegalCarteDIdentiteBiometriqueCedeao.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1 01 19800115 12345 6", nil)
        XCTAssertTrue(SenegalCarteDIdentiteBiometriqueCedeao.isValid("1 01 19800115 12345 6"))
        let id = try SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6")
        sameBytes(id.value, SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6"))
        sameBytes(id.value, "10119800115123456")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SenegalCarteDIdentiteBiometriqueCedeao("1 01 19800115 12345 6"), id)
        XCTAssertEqual(SenegalCarteDIdentiteBiometriqueCedeao(id.description), id)
        XCTAssertEqual(try SenegalCarteDIdentiteBiometriqueCedeao.parse(SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SenegalCarteDIdentiteBiometriqueCedeao.parse(SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"10119800115123456\"]")
        XCTAssertEqual(try JSONDecoder().decode([SenegalCarteDIdentiteBiometriqueCedeao].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SenegalCarteDIdentiteBiometriqueCedeao].self, from: Data("[\"§ 01 19800115 12345 6\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SenegalCarteDIdentiteBiometriqueCedeao.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SenegalCarteDIdentiteBiometriqueCedeao(value) == nil, want != nil)
            do {
                let id = try SenegalCarteDIdentiteBiometriqueCedeao.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SenegalCarteDIdentiteBiometriqueCedeao.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SenegalCarteDIdentiteBiometriqueCedeao.compact(value)
            sameBytes(SenegalCarteDIdentiteBiometriqueCedeao.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1 01 19800115 12345 6".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SenegalCarteDIdentiteBiometriqueCedeao.validate(value)
                _ = SenegalCarteDIdentiteBiometriqueCedeao.compact(value)
                _ = SenegalCarteDIdentiteBiometriqueCedeao(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SenegalCarteDIdentiteBiometriqueCedeao.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SenegalCarteDIdentiteBiometriqueCedeao.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SenegalCarteDIdentiteBiometriqueCedeao.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SenegalCarteDIdentiteBiometriqueCedeao.validate("§ 01 19800115 12345 6")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("1011980011512345", .length)
        expect("30119800115123456", .structure)
        expect("10119800230123456", .date)
        expect("21420000229000011", nil)
    }
}
