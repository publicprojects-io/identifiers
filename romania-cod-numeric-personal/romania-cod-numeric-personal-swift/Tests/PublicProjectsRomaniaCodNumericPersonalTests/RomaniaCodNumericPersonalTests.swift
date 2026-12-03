import Foundation
import XCTest
import PublicProjectsRomaniaCodNumericPersonal

final class RomaniaCodNumericPersonalTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1800101221144", nil),
        ("1800101221145", .checksum),
        ("1800101991144", .structure),
        ("1800231221144", .date),
        ("180010122114", .length),
        ("180010122114x", .characters),
        ("5000229510010", nil),
        ("7990229010012", nil),
        ("1800101010041", nil),
        ("0800101221144", .structure),
        ("1800101471144", .structure),
        ("3000229010010", .date),
        ("§800101221144", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(RomaniaCodNumericPersonal.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1800101221144", nil)
        XCTAssertTrue(RomaniaCodNumericPersonal.isValid("1800101221144"))
        let id = try RomaniaCodNumericPersonal.parse("1800101221144")
        sameBytes(id.value, RomaniaCodNumericPersonal.compact("1800101221144"))
        sameBytes(id.value, "1800101221144")
        sameBytes(id.description, id.value)
        XCTAssertEqual(RomaniaCodNumericPersonal("1800101221144"), id)
        XCTAssertEqual(RomaniaCodNumericPersonal(id.description), id)
        XCTAssertEqual(try RomaniaCodNumericPersonal.parse(RomaniaCodNumericPersonal.compact("1800101221144")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try RomaniaCodNumericPersonal.parse(RomaniaCodNumericPersonal.compact("1800101221144"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1800101221144\"]")
        XCTAssertEqual(try JSONDecoder().decode([RomaniaCodNumericPersonal].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([RomaniaCodNumericPersonal].self, from: Data("[\"§800101221144\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(RomaniaCodNumericPersonal.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(RomaniaCodNumericPersonal(value) == nil, want != nil)
            do {
                let id = try RomaniaCodNumericPersonal.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, RomaniaCodNumericPersonal.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = RomaniaCodNumericPersonal.compact(value)
            sameBytes(RomaniaCodNumericPersonal.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1800101221144".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = RomaniaCodNumericPersonal.validate(value)
                _ = RomaniaCodNumericPersonal.compact(value)
                _ = RomaniaCodNumericPersonal(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = RomaniaCodNumericPersonal.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = RomaniaCodNumericPersonal.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = RomaniaCodNumericPersonal.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = RomaniaCodNumericPersonal.validate("§800101221144")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksCountiesForeignersAndRemainderTen() {
        expect("5000229510010", nil)
        expect("7990229010012", nil)
        expect("1800101010041", nil)
        expect("0800101221144", .structure)
        expect("1800101471144", .structure)
        expect("3000229010010", .date)
        expect("1800101221145", .checksum)
    }
}
