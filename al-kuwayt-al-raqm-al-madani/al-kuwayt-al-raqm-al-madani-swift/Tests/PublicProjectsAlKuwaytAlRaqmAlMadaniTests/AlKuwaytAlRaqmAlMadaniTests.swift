import Foundation
import XCTest
import PublicProjectsAlKuwaytAlRaqmAlMadani

final class AlKuwaytAlRaqmAlMadaniTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("290011501239", nil),
        ("29001150123", .length),
        ("190011501239", .structure),
        ("290013501239", .date),
        ("290011501238", .checksum),
        ("290011501247", nil),
        ("000000000027", .structure),
        ("§90011501239", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(AlKuwaytAlRaqmAlMadani.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("290011501239", nil)
        XCTAssertTrue(AlKuwaytAlRaqmAlMadani.isValid("290011501239"))
        let id = try AlKuwaytAlRaqmAlMadani.parse("290011501239")
        sameBytes(id.value, AlKuwaytAlRaqmAlMadani.compact("290011501239"))
        sameBytes(id.value, "290011501239")
        sameBytes(id.description, id.value)
        XCTAssertEqual(AlKuwaytAlRaqmAlMadani("290011501239"), id)
        XCTAssertEqual(AlKuwaytAlRaqmAlMadani(id.description), id)
        XCTAssertEqual(try AlKuwaytAlRaqmAlMadani.parse(AlKuwaytAlRaqmAlMadani.compact("290011501239")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try AlKuwaytAlRaqmAlMadani.parse(AlKuwaytAlRaqmAlMadani.compact("290011501239"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"290011501239\"]")
        XCTAssertEqual(try JSONDecoder().decode([AlKuwaytAlRaqmAlMadani].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([AlKuwaytAlRaqmAlMadani].self, from: Data("[\"§90011501239\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(AlKuwaytAlRaqmAlMadani.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(AlKuwaytAlRaqmAlMadani(value) == nil, want != nil)
            do {
                let id = try AlKuwaytAlRaqmAlMadani.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, AlKuwaytAlRaqmAlMadani.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = AlKuwaytAlRaqmAlMadani.compact(value)
            sameBytes(AlKuwaytAlRaqmAlMadani.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("290011501239".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = AlKuwaytAlRaqmAlMadani.validate(value)
                _ = AlKuwaytAlRaqmAlMadani.compact(value)
                _ = AlKuwaytAlRaqmAlMadani(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = AlKuwaytAlRaqmAlMadani.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = AlKuwaytAlRaqmAlMadani.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = AlKuwaytAlRaqmAlMadani.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = AlKuwaytAlRaqmAlMadani.validate("§90011501239")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("29001150123", .length)
        expect("190011501239", .structure)
        expect("290013501239", .date)
        expect("290011501238", .checksum)
        expect("290011501247", nil)
        expect("000000000027", .structure)
    }
}
