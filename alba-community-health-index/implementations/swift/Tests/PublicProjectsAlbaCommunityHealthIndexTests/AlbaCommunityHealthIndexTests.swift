import Foundation
import XCTest
import PublicProjectsAlbaCommunityHealthIndex

final class AlbaCommunityHealthIndexTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("010180 1238", nil),
        ("0101801239", .checksum),
        ("3201801238", .date),
        ("010101001", .length),
        ("§10180 1238", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(AlbaCommunityHealthIndex.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("010180 1238", nil)
        XCTAssertTrue(AlbaCommunityHealthIndex.isValid("010180 1238"))
        let id = try AlbaCommunityHealthIndex.parse("010180 1238")
        sameBytes(id.value, AlbaCommunityHealthIndex.compact("010180 1238"))
        sameBytes(id.value, "0101801238")
        sameBytes(id.description, id.value)
        XCTAssertEqual(AlbaCommunityHealthIndex("010180 1238"), id)
        XCTAssertEqual(AlbaCommunityHealthIndex(id.description), id)
        XCTAssertEqual(try AlbaCommunityHealthIndex.parse(AlbaCommunityHealthIndex.compact("010180 1238")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try AlbaCommunityHealthIndex.parse(AlbaCommunityHealthIndex.compact("010180 1238"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"0101801238\"]")
        XCTAssertEqual(try JSONDecoder().decode([AlbaCommunityHealthIndex].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([AlbaCommunityHealthIndex].self, from: Data("[\"§10180 1238\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(AlbaCommunityHealthIndex.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(AlbaCommunityHealthIndex(value) == nil, want != nil)
            do {
                let id = try AlbaCommunityHealthIndex.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, AlbaCommunityHealthIndex.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = AlbaCommunityHealthIndex.compact(value)
            sameBytes(AlbaCommunityHealthIndex.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("010180 1238".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = AlbaCommunityHealthIndex.validate(value)
                _ = AlbaCommunityHealthIndex.compact(value)
                _ = AlbaCommunityHealthIndex(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = AlbaCommunityHealthIndex.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = AlbaCommunityHealthIndex.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = AlbaCommunityHealthIndex.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = AlbaCommunityHealthIndex.validate("§10180 1238")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testRejectsWrongCheckAndBadDate() {
        // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
        expect("0101801239", .checksum)
        // Day 32 does not exist in any month, so the date rule fires before the checksum.
        expect("3201801238", .date)
        // Nine digits is one short of the required ten.
        expect("010101001", .length)
    }
}
