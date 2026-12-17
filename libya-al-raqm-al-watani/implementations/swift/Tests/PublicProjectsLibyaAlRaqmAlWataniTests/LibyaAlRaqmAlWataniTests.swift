import Foundation
import XCTest
import PublicProjectsLibyaAlRaqmAlWatani

final class LibyaAlRaqmAlWataniTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("119800012345", nil),
        ("11980001234", .length),
        ("319800012345", .structure),
        ("118800012345", .structure),
        ("220050012345", nil),
        ("§19800012345", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(LibyaAlRaqmAlWatani.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("119800012345", nil)
        XCTAssertTrue(LibyaAlRaqmAlWatani.isValid("119800012345"))
        let id = try LibyaAlRaqmAlWatani.parse("119800012345")
        sameBytes(id.value, LibyaAlRaqmAlWatani.compact("119800012345"))
        sameBytes(id.value, "119800012345")
        sameBytes(id.description, id.value)
        XCTAssertEqual(LibyaAlRaqmAlWatani("119800012345"), id)
        XCTAssertEqual(LibyaAlRaqmAlWatani(id.description), id)
        XCTAssertEqual(try LibyaAlRaqmAlWatani.parse(LibyaAlRaqmAlWatani.compact("119800012345")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try LibyaAlRaqmAlWatani.parse(LibyaAlRaqmAlWatani.compact("119800012345"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"119800012345\"]")
        XCTAssertEqual(try JSONDecoder().decode([LibyaAlRaqmAlWatani].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([LibyaAlRaqmAlWatani].self, from: Data("[\"§19800012345\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(LibyaAlRaqmAlWatani.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(LibyaAlRaqmAlWatani(value) == nil, want != nil)
            do {
                let id = try LibyaAlRaqmAlWatani.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, LibyaAlRaqmAlWatani.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = LibyaAlRaqmAlWatani.compact(value)
            sameBytes(LibyaAlRaqmAlWatani.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("119800012345".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = LibyaAlRaqmAlWatani.validate(value)
                _ = LibyaAlRaqmAlWatani.compact(value)
                _ = LibyaAlRaqmAlWatani(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = LibyaAlRaqmAlWatani.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = LibyaAlRaqmAlWatani.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = LibyaAlRaqmAlWatani.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = LibyaAlRaqmAlWatani.validate("§19800012345")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("11980001234", .length)
        expect("319800012345", .structure)
        expect("118800012345", .structure)
        expect("220050012345", nil)
    }
}
