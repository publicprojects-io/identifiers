import Foundation
import XCTest
import PublicProjectsPrathetThaiLekPrajamTuaPrachachon

final class PrathetThaiLekPrajamTuaPrachachonTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1-1017-00203-51-4", nil),
        ("1-1017-00207-03-0", nil),
        ("1-1017-00207-03", .length),
        ("0101700203514", .checksum),
        ("§-1017-00203-51-4", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PrathetThaiLekPrajamTuaPrachachon.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1-1017-00203-51-4", nil)
        XCTAssertTrue(PrathetThaiLekPrajamTuaPrachachon.isValid("1-1017-00203-51-4"))
        let id = try PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4")
        sameBytes(id.value, PrathetThaiLekPrajamTuaPrachachon.compact("1-1017-00203-51-4"))
        sameBytes(id.value, "1101700203514")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PrathetThaiLekPrajamTuaPrachachon("1-1017-00203-51-4"), id)
        XCTAssertEqual(PrathetThaiLekPrajamTuaPrachachon(id.description), id)
        XCTAssertEqual(try PrathetThaiLekPrajamTuaPrachachon.parse(PrathetThaiLekPrajamTuaPrachachon.compact("1-1017-00203-51-4")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PrathetThaiLekPrajamTuaPrachachon.parse(PrathetThaiLekPrajamTuaPrachachon.compact("1-1017-00203-51-4"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1101700203514\"]")
        XCTAssertEqual(try JSONDecoder().decode([PrathetThaiLekPrajamTuaPrachachon].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PrathetThaiLekPrajamTuaPrachachon].self, from: Data("[\"§-1017-00203-51-4\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PrathetThaiLekPrajamTuaPrachachon.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PrathetThaiLekPrajamTuaPrachachon(value) == nil, want != nil)
            do {
                let id = try PrathetThaiLekPrajamTuaPrachachon.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PrathetThaiLekPrajamTuaPrachachon.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PrathetThaiLekPrajamTuaPrachachon.compact(value)
            sameBytes(PrathetThaiLekPrajamTuaPrachachon.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1-1017-00203-51-4".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PrathetThaiLekPrajamTuaPrachachon.validate(value)
                _ = PrathetThaiLekPrajamTuaPrachachon.compact(value)
                _ = PrathetThaiLekPrajamTuaPrachachon(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PrathetThaiLekPrajamTuaPrachachon.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PrathetThaiLekPrajamTuaPrachachon.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PrathetThaiLekPrajamTuaPrachachon.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PrathetThaiLekPrajamTuaPrachachon.validate("§-1017-00203-51-4")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("0101700203514", .checksum)
    }
}
