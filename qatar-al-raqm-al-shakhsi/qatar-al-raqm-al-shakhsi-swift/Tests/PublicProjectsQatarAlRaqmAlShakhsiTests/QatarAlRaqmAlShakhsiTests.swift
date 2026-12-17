import Foundation
import XCTest
import PublicProjectsQatarAlRaqmAlShakhsi

final class QatarAlRaqmAlShakhsiTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("28563412345", nil),
        ("2856341234", .length),
        ("18563412345", .structure),
        ("§8563412345", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(QatarAlRaqmAlShakhsi.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("28563412345", nil)
        XCTAssertTrue(QatarAlRaqmAlShakhsi.isValid("28563412345"))
        let id = try QatarAlRaqmAlShakhsi.parse("28563412345")
        sameBytes(id.value, QatarAlRaqmAlShakhsi.compact("28563412345"))
        sameBytes(id.value, "28563412345")
        sameBytes(id.description, id.value)
        XCTAssertEqual(QatarAlRaqmAlShakhsi("28563412345"), id)
        XCTAssertEqual(QatarAlRaqmAlShakhsi(id.description), id)
        XCTAssertEqual(try QatarAlRaqmAlShakhsi.parse(QatarAlRaqmAlShakhsi.compact("28563412345")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try QatarAlRaqmAlShakhsi.parse(QatarAlRaqmAlShakhsi.compact("28563412345"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"28563412345\"]")
        XCTAssertEqual(try JSONDecoder().decode([QatarAlRaqmAlShakhsi].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([QatarAlRaqmAlShakhsi].self, from: Data("[\"§8563412345\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(QatarAlRaqmAlShakhsi.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(QatarAlRaqmAlShakhsi(value) == nil, want != nil)
            do {
                let id = try QatarAlRaqmAlShakhsi.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, QatarAlRaqmAlShakhsi.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = QatarAlRaqmAlShakhsi.compact(value)
            sameBytes(QatarAlRaqmAlShakhsi.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("28563412345".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = QatarAlRaqmAlShakhsi.validate(value)
                _ = QatarAlRaqmAlShakhsi.compact(value)
                _ = QatarAlRaqmAlShakhsi(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = QatarAlRaqmAlShakhsi.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = QatarAlRaqmAlShakhsi.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = QatarAlRaqmAlShakhsi.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = QatarAlRaqmAlShakhsi.validate("§8563412345")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("2856341234", .length)
        expect("18563412345", .structure)
    }
}
