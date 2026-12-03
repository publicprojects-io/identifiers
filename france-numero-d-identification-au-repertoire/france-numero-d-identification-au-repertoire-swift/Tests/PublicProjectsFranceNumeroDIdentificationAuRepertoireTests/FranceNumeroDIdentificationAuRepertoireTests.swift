import Foundation
import XCTest
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

final class FranceNumeroDIdentificationAuRepertoireTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("2 55 08 14 168 025 38", nil),
        ("185072C12345600", .characters),
        ("1850775123456", .length),
        ("1850775123456x1", .characters),
        ("A55081416802538", .structure),
        ("055081416802538", .checksum),
        ("§ 55 08 14 168 025 38", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(FranceNumeroDIdentificationAuRepertoire.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("2 55 08 14 168 025 38", nil)
        XCTAssertTrue(FranceNumeroDIdentificationAuRepertoire.isValid("2 55 08 14 168 025 38"))
        let id = try FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38")
        sameBytes(id.value, FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38"))
        sameBytes(id.value, "255081416802538")
        sameBytes(id.description, id.value)
        XCTAssertEqual(FranceNumeroDIdentificationAuRepertoire("2 55 08 14 168 025 38"), id)
        XCTAssertEqual(FranceNumeroDIdentificationAuRepertoire(id.description), id)
        XCTAssertEqual(try FranceNumeroDIdentificationAuRepertoire.parse(FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try FranceNumeroDIdentificationAuRepertoire.parse(FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"255081416802538\"]")
        XCTAssertEqual(try JSONDecoder().decode([FranceNumeroDIdentificationAuRepertoire].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([FranceNumeroDIdentificationAuRepertoire].self, from: Data("[\"§ 55 08 14 168 025 38\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(FranceNumeroDIdentificationAuRepertoire.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(FranceNumeroDIdentificationAuRepertoire(value) == nil, want != nil)
            do {
                let id = try FranceNumeroDIdentificationAuRepertoire.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, FranceNumeroDIdentificationAuRepertoire.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = FranceNumeroDIdentificationAuRepertoire.compact(value)
            sameBytes(FranceNumeroDIdentificationAuRepertoire.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("2 55 08 14 168 025 38".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = FranceNumeroDIdentificationAuRepertoire.validate(value)
                _ = FranceNumeroDIdentificationAuRepertoire.compact(value)
                _ = FranceNumeroDIdentificationAuRepertoire(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = FranceNumeroDIdentificationAuRepertoire.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = FranceNumeroDIdentificationAuRepertoire.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = FranceNumeroDIdentificationAuRepertoire.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("A55081416802538", .structure)
        expect("055081416802538", .checksum)
    }
}
