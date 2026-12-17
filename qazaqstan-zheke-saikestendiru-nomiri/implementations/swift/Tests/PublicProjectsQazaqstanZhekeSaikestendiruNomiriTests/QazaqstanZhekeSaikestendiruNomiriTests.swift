import Foundation
import XCTest
import PublicProjectsQazaqstanZhekeSaikestendiruNomiri

final class QazaqstanZhekeSaikestendiruNomiriTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("950101300016", nil),
        ("850101701234", .structure),
        ("851301501234", .date),
        ("8501015012", .length),
        ("050101300016", .checksum),
        ("§50101300016", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(QazaqstanZhekeSaikestendiruNomiri.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("950101300016", nil)
        XCTAssertTrue(QazaqstanZhekeSaikestendiruNomiri.isValid("950101300016"))
        let id = try QazaqstanZhekeSaikestendiruNomiri.parse("950101300016")
        sameBytes(id.value, QazaqstanZhekeSaikestendiruNomiri.compact("950101300016"))
        sameBytes(id.value, "950101300016")
        sameBytes(id.description, id.value)
        XCTAssertEqual(QazaqstanZhekeSaikestendiruNomiri("950101300016"), id)
        XCTAssertEqual(QazaqstanZhekeSaikestendiruNomiri(id.description), id)
        XCTAssertEqual(try QazaqstanZhekeSaikestendiruNomiri.parse(QazaqstanZhekeSaikestendiruNomiri.compact("950101300016")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try QazaqstanZhekeSaikestendiruNomiri.parse(QazaqstanZhekeSaikestendiruNomiri.compact("950101300016"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"950101300016\"]")
        XCTAssertEqual(try JSONDecoder().decode([QazaqstanZhekeSaikestendiruNomiri].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([QazaqstanZhekeSaikestendiruNomiri].self, from: Data("[\"§50101300016\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(QazaqstanZhekeSaikestendiruNomiri.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(QazaqstanZhekeSaikestendiruNomiri(value) == nil, want != nil)
            do {
                let id = try QazaqstanZhekeSaikestendiruNomiri.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, QazaqstanZhekeSaikestendiruNomiri.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = QazaqstanZhekeSaikestendiruNomiri.compact(value)
            sameBytes(QazaqstanZhekeSaikestendiruNomiri.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("950101300016".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = QazaqstanZhekeSaikestendiruNomiri.validate(value)
                _ = QazaqstanZhekeSaikestendiruNomiri.compact(value)
                _ = QazaqstanZhekeSaikestendiruNomiri(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = QazaqstanZhekeSaikestendiruNomiri.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = QazaqstanZhekeSaikestendiruNomiri.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = QazaqstanZhekeSaikestendiruNomiri.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = QazaqstanZhekeSaikestendiruNomiri.validate("§50101300016")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("050101300016", .checksum)
    }
}
