import Foundation
import XCTest
import PublicProjectsPolskaNumerIdentyfikacjiPodatkowej

final class PolskaNumerIdentyfikacjiPodatkowejTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("123-456-32-18", nil),
        ("526-025-02-74", nil),
        ("526-025-02", .length),
        ("0234563218", .checksum),
        ("§23-456-32-18", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PolskaNumerIdentyfikacjiPodatkowej.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("123-456-32-18", nil)
        XCTAssertTrue(PolskaNumerIdentyfikacjiPodatkowej.isValid("123-456-32-18"))
        let id = try PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18")
        sameBytes(id.value, PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18"))
        sameBytes(id.value, "1234563218")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PolskaNumerIdentyfikacjiPodatkowej("123-456-32-18"), id)
        XCTAssertEqual(PolskaNumerIdentyfikacjiPodatkowej(id.description), id)
        XCTAssertEqual(try PolskaNumerIdentyfikacjiPodatkowej.parse(PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PolskaNumerIdentyfikacjiPodatkowej.parse(PolskaNumerIdentyfikacjiPodatkowej.compact("123-456-32-18"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1234563218\"]")
        XCTAssertEqual(try JSONDecoder().decode([PolskaNumerIdentyfikacjiPodatkowej].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PolskaNumerIdentyfikacjiPodatkowej].self, from: Data("[\"§23-456-32-18\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PolskaNumerIdentyfikacjiPodatkowej.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PolskaNumerIdentyfikacjiPodatkowej(value) == nil, want != nil)
            do {
                let id = try PolskaNumerIdentyfikacjiPodatkowej.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PolskaNumerIdentyfikacjiPodatkowej.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PolskaNumerIdentyfikacjiPodatkowej.compact(value)
            sameBytes(PolskaNumerIdentyfikacjiPodatkowej.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("123-456-32-18".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PolskaNumerIdentyfikacjiPodatkowej.validate(value)
                _ = PolskaNumerIdentyfikacjiPodatkowej.compact(value)
                _ = PolskaNumerIdentyfikacjiPodatkowej(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PolskaNumerIdentyfikacjiPodatkowej.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PolskaNumerIdentyfikacjiPodatkowej.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PolskaNumerIdentyfikacjiPodatkowej.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PolskaNumerIdentyfikacjiPodatkowej.validate("§23-456-32-18")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("0234563218", .checksum)
    }
}
