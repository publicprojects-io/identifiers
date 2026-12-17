import Foundation
import XCTest
import PublicProjectsMongolRegistriinDugaar

final class MongolRegistriinDugaarTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("УБ90010112", nil),
        ("УБ9001011", .length),
        ("У190010112", .structure),
        ("УБ90130112", .date),
        ("ӨҮ02270934", nil),
        ("уб90010112", .characters),
        ("UB90010112", .characters),
        ("§Б90010112", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(MongolRegistriinDugaar.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("УБ90010112", nil)
        XCTAssertTrue(MongolRegistriinDugaar.isValid("УБ90010112"))
        let id = try MongolRegistriinDugaar.parse("УБ90010112")
        sameBytes(id.value, MongolRegistriinDugaar.compact("УБ90010112"))
        sameBytes(id.value, "УБ90010112")
        sameBytes(id.description, id.value)
        XCTAssertEqual(MongolRegistriinDugaar("УБ90010112"), id)
        XCTAssertEqual(MongolRegistriinDugaar(id.description), id)
        XCTAssertEqual(try MongolRegistriinDugaar.parse(MongolRegistriinDugaar.compact("УБ90010112")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try MongolRegistriinDugaar.parse(MongolRegistriinDugaar.compact("УБ90010112"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"УБ90010112\"]")
        XCTAssertEqual(try JSONDecoder().decode([MongolRegistriinDugaar].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([MongolRegistriinDugaar].self, from: Data("[\"§Б90010112\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(MongolRegistriinDugaar.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(MongolRegistriinDugaar(value) == nil, want != nil)
            do {
                let id = try MongolRegistriinDugaar.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, MongolRegistriinDugaar.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = MongolRegistriinDugaar.compact(value)
            sameBytes(MongolRegistriinDugaar.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("УБ90010112".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = MongolRegistriinDugaar.validate(value)
                _ = MongolRegistriinDugaar.compact(value)
                _ = MongolRegistriinDugaar(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = MongolRegistriinDugaar.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = MongolRegistriinDugaar.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = MongolRegistriinDugaar.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = MongolRegistriinDugaar.validate("§Б90010112")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("УБ9001011", .length)
        expect("У190010112", .structure)
        expect("УБ90130112", .date)
        expect("ӨҮ02270934", nil)
        expect("уб90010112", .characters)
        expect("UB90010112", .characters)
    }
}
