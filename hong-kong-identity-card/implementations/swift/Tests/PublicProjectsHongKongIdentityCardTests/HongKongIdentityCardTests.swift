import Foundation
import XCTest
import PublicProjectsHongKongIdentityCard

final class HongKongIdentityCardTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("A123456(3)", nil),
        ("A1234563", nil),
        ("A123456(4)", .checksum),
        ("123456AB(3)", .structure),
        ("A12345(3)", .length),
        ("a123456(3)", .characters),
        ("AB123402(A)", nil),
        ("A123404(0)", nil),
        ("ABC12345(6)", .structure),
        ("A123456(B)", .structure),
        ("§123456(3)", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(HongKongIdentityCard.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("A123456(3)", nil)
        XCTAssertTrue(HongKongIdentityCard.isValid("A123456(3)"))
        let id = try HongKongIdentityCard.parse("A123456(3)")
        sameBytes(id.value, HongKongIdentityCard.compact("A123456(3)"))
        sameBytes(id.value, "A1234563")
        sameBytes(id.description, id.value)
        XCTAssertEqual(HongKongIdentityCard("A123456(3)"), id)
        XCTAssertEqual(HongKongIdentityCard(id.description), id)
        XCTAssertEqual(try HongKongIdentityCard.parse(HongKongIdentityCard.compact("A123456(3)")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try HongKongIdentityCard.parse(HongKongIdentityCard.compact("A123456(3)"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"A1234563\"]")
        XCTAssertEqual(try JSONDecoder().decode([HongKongIdentityCard].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([HongKongIdentityCard].self, from: Data("[\"§123456(3)\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(HongKongIdentityCard.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(HongKongIdentityCard(value) == nil, want != nil)
            do {
                let id = try HongKongIdentityCard.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, HongKongIdentityCard.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = HongKongIdentityCard.compact(value)
            sameBytes(HongKongIdentityCard.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("A123456(3)".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = HongKongIdentityCard.validate(value)
                _ = HongKongIdentityCard.compact(value)
                _ = HongKongIdentityCard(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = HongKongIdentityCard.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = HongKongIdentityCard.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = HongKongIdentityCard.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = HongKongIdentityCard.validate("§123456(3)")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksOneAndTwoLetterPrefixes() {
        expect("A123456(3)", nil)
        expect("AB123402(A)", nil)
        expect("A123404(0)", nil)
        expect("ABC12345(6)", .structure)
        expect("A123456(B)", .structure)
        expect("A123456(4)", .checksum)
    }
}
