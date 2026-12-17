import Foundation
import XCTest
import PublicProjectsItaliaCodiceFiscale

final class ItaliaCodiceFiscaleTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("RSSMRA85T10A562S", nil),
        ("RSSMRA85T10A562T", .checksum),
        ("RSSMRA85F10A562S", .date),
        ("RSSMRA85T32A562S", .date),
        ("1SSMRA85T10A562S", .structure),
        ("RSSMRA85T10A562", .length),
        ("rssmra85t10a562s", .characters),
        ("RSSMRA62B25E205I", nil),
        ("RSSMRA62B25E205Y", .checksum),
        ("RSSMRA85T50A562W", nil),
        ("RSSMRA85T10A56NH", nil),
        ("RSSMRA85G10A562S", .date),
        ("RSSMRA85B70A562S", .date),
        ("RSSMRA85T101562S", .structure),
        ("§SSMRA85T10A562S", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(ItaliaCodiceFiscale.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("RSSMRA85T10A562S", nil)
        XCTAssertTrue(ItaliaCodiceFiscale.isValid("RSSMRA85T10A562S"))
        let id = try ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
        sameBytes(id.value, ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"))
        sameBytes(id.value, "RSSMRA85T10A562S")
        sameBytes(id.description, id.value)
        XCTAssertEqual(ItaliaCodiceFiscale("RSSMRA85T10A562S"), id)
        XCTAssertEqual(ItaliaCodiceFiscale(id.description), id)
        XCTAssertEqual(try ItaliaCodiceFiscale.parse(ItaliaCodiceFiscale.compact("RSSMRA85T10A562S")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try ItaliaCodiceFiscale.parse(ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"RSSMRA85T10A562S\"]")
        XCTAssertEqual(try JSONDecoder().decode([ItaliaCodiceFiscale].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([ItaliaCodiceFiscale].self, from: Data("[\"§SSMRA85T10A562S\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(ItaliaCodiceFiscale.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(ItaliaCodiceFiscale(value) == nil, want != nil)
            do {
                let id = try ItaliaCodiceFiscale.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, ItaliaCodiceFiscale.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = ItaliaCodiceFiscale.compact(value)
            sameBytes(ItaliaCodiceFiscale.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("RSSMRA85T10A562S".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = ItaliaCodiceFiscale.validate(value)
                _ = ItaliaCodiceFiscale.compact(value)
                _ = ItaliaCodiceFiscale(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = ItaliaCodiceFiscale.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = ItaliaCodiceFiscale.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = ItaliaCodiceFiscale.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = ItaliaCodiceFiscale.validate("§SSMRA85T10A562S")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("RSSMRA62B25E205I", nil)
        expect("RSSMRA62B25E205Y", .checksum)
    }

    func testChecksFemaleDayAndOmocodia() {
        expect("RSSMRA85T50A562W", nil)
        expect("RSSMRA85T10A56NH", nil)
        expect("RSSMRA85G10A562S", .date)
        expect("RSSMRA85B70A562S", .date)
        expect("RSSMRA85T101562S", .structure)
    }
}
