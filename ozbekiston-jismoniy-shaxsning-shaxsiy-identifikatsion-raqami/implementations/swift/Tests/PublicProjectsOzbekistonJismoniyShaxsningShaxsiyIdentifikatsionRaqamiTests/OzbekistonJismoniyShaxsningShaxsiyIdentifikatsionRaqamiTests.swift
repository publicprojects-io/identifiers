import Foundation
import XCTest
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

final class OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("31234567890123", nil),
        ("3123456789012", .length),
        ("01234567890123", .structure),
        ("§1234567890123", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("31234567890123", nil)
        XCTAssertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid("31234567890123"))
        let id = try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123")
        sameBytes(id.value, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123"))
        sameBytes(id.value, "31234567890123")
        sameBytes(id.description, id.value)
        XCTAssertEqual(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami("31234567890123"), id)
        XCTAssertEqual(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami(id.description), id)
        XCTAssertEqual(try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"31234567890123\"]")
        XCTAssertEqual(try JSONDecoder().decode([OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami].self, from: Data("[\"§1234567890123\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami(value) == nil, want != nil)
            do {
                let id = try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(value)
            sameBytes(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("31234567890123".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(value)
                _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(value)
                _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("3123456789012", .length)
        expect("01234567890123", .structure)
    }
}
