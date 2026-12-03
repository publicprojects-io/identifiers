import Foundation
import XCTest
import PublicProjectsMalaysiaKadPengenalan

final class MalaysiaKadPengenalanTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("800101-14-5678", nil),
        ("801301-14-5678", .date),
        ("800431-14-5678", .date),
        ("800101-14-567", .length),
        ("800101-14-567x", .characters),
        ("990229-14-5678", nil),
        ("800230-14-5678", .date),
        ("§00101-14-5678", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(MalaysiaKadPengenalan.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("800101-14-5678", nil)
        XCTAssertTrue(MalaysiaKadPengenalan.isValid("800101-14-5678"))
        let id = try MalaysiaKadPengenalan.parse("800101-14-5678")
        sameBytes(id.value, MalaysiaKadPengenalan.compact("800101-14-5678"))
        sameBytes(id.value, "800101145678")
        sameBytes(id.description, id.value)
        XCTAssertEqual(MalaysiaKadPengenalan("800101-14-5678"), id)
        XCTAssertEqual(MalaysiaKadPengenalan(id.description), id)
        XCTAssertEqual(try MalaysiaKadPengenalan.parse(MalaysiaKadPengenalan.compact("800101-14-5678")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try MalaysiaKadPengenalan.parse(MalaysiaKadPengenalan.compact("800101-14-5678"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"800101145678\"]")
        XCTAssertEqual(try JSONDecoder().decode([MalaysiaKadPengenalan].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([MalaysiaKadPengenalan].self, from: Data("[\"§00101-14-5678\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(MalaysiaKadPengenalan.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(MalaysiaKadPengenalan(value) == nil, want != nil)
            do {
                let id = try MalaysiaKadPengenalan.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, MalaysiaKadPengenalan.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = MalaysiaKadPengenalan.compact(value)
            sameBytes(MalaysiaKadPengenalan.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("800101-14-5678".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = MalaysiaKadPengenalan.validate(value)
                _ = MalaysiaKadPengenalan.compact(value)
                _ = MalaysiaKadPengenalan(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = MalaysiaKadPengenalan.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = MalaysiaKadPengenalan.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = MalaysiaKadPengenalan.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = MalaysiaKadPengenalan.validate("§00101-14-5678")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksMonthDayAndLeapDay() {
        expect("800101-14-5678", nil)
        expect("990229-14-5678", nil)
        expect("800230-14-5678", .date)
    }
}
