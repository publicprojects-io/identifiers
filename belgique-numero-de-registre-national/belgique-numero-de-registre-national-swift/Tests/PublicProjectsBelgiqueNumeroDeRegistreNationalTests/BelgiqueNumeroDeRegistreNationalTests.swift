import Foundation
import XCTest
import PublicProjectsBelgiqueNumeroDeRegistreNational

final class BelgiqueNumeroDeRegistreNationalTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("85.07.30-033.28", nil),
        ("85.07.30-033.29", .checksum),
        ("85.19.30-033.28", .date),
        ("85.07.32-033.28", .date),
        ("85.07.30-000.28", .structure),
        ("85.07.30-033.2", .length),
        ("85.07.30-033.2x", .characters),
        ("20.01.01-001.37", nil),
        ("00.01.01-001.05", nil),
        ("85.27.30-033.71", nil),
        ("85.47.30-033.17", nil),
        ("85.00.00-001.38", nil),
        ("85.13.01-001.00", .date),
        ("85.07.30-000.61", .structure),
        ("§5.07.30-033.28", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(BelgiqueNumeroDeRegistreNational.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("85.07.30-033.28", nil)
        XCTAssertTrue(BelgiqueNumeroDeRegistreNational.isValid("85.07.30-033.28"))
        let id = try BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
        sameBytes(id.value, BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"))
        sameBytes(id.value, "85073003328")
        sameBytes(id.description, id.value)
        XCTAssertEqual(BelgiqueNumeroDeRegistreNational("85.07.30-033.28"), id)
        XCTAssertEqual(BelgiqueNumeroDeRegistreNational(id.description), id)
        XCTAssertEqual(try BelgiqueNumeroDeRegistreNational.parse(BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try BelgiqueNumeroDeRegistreNational.parse(BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"85073003328\"]")
        XCTAssertEqual(try JSONDecoder().decode([BelgiqueNumeroDeRegistreNational].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([BelgiqueNumeroDeRegistreNational].self, from: Data("[\"§5.07.30-033.28\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(BelgiqueNumeroDeRegistreNational.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(BelgiqueNumeroDeRegistreNational(value) == nil, want != nil)
            do {
                let id = try BelgiqueNumeroDeRegistreNational.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, BelgiqueNumeroDeRegistreNational.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = BelgiqueNumeroDeRegistreNational.compact(value)
            sameBytes(BelgiqueNumeroDeRegistreNational.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("85.07.30-033.28".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = BelgiqueNumeroDeRegistreNational.validate(value)
                _ = BelgiqueNumeroDeRegistreNational.compact(value)
                _ = BelgiqueNumeroDeRegistreNational(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = BelgiqueNumeroDeRegistreNational.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = BelgiqueNumeroDeRegistreNational.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = BelgiqueNumeroDeRegistreNational.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("20.01.01-001.37", nil)
    }

    func testChecksCenturyBisMonthsAndSerial() {
        expect("00.01.01-001.05", nil)
        expect("85.27.30-033.71", nil)
        expect("85.47.30-033.17", nil)
        expect("85.00.00-001.38", nil)
        expect("85.13.01-001.00", .date)
        expect("85.07.30-000.61", .structure)
        expect("85.07.30-033.29", .checksum)
    }
}
