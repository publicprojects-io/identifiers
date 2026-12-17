import Foundation
import XCTest
import PublicProjectsPakistanComputerizedNationalIdentityCard

final class PakistanComputerizedNationalIdentityCardTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("35202-1234567-1", nil),
        ("352021234567", .length),
        ("0520212345671", .structure),
        ("§5202-1234567-1", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(PakistanComputerizedNationalIdentityCard.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("35202-1234567-1", nil)
        XCTAssertTrue(PakistanComputerizedNationalIdentityCard.isValid("35202-1234567-1"))
        let id = try PakistanComputerizedNationalIdentityCard.parse("35202-1234567-1")
        sameBytes(id.value, PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1"))
        sameBytes(id.value, "3520212345671")
        sameBytes(id.description, id.value)
        XCTAssertEqual(PakistanComputerizedNationalIdentityCard("35202-1234567-1"), id)
        XCTAssertEqual(PakistanComputerizedNationalIdentityCard(id.description), id)
        XCTAssertEqual(try PakistanComputerizedNationalIdentityCard.parse(PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try PakistanComputerizedNationalIdentityCard.parse(PakistanComputerizedNationalIdentityCard.compact("35202-1234567-1"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"3520212345671\"]")
        XCTAssertEqual(try JSONDecoder().decode([PakistanComputerizedNationalIdentityCard].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([PakistanComputerizedNationalIdentityCard].self, from: Data("[\"§5202-1234567-1\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(PakistanComputerizedNationalIdentityCard.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(PakistanComputerizedNationalIdentityCard(value) == nil, want != nil)
            do {
                let id = try PakistanComputerizedNationalIdentityCard.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, PakistanComputerizedNationalIdentityCard.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = PakistanComputerizedNationalIdentityCard.compact(value)
            sameBytes(PakistanComputerizedNationalIdentityCard.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("35202-1234567-1".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = PakistanComputerizedNationalIdentityCard.validate(value)
                _ = PakistanComputerizedNationalIdentityCard.compact(value)
                _ = PakistanComputerizedNationalIdentityCard(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = PakistanComputerizedNationalIdentityCard.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = PakistanComputerizedNationalIdentityCard.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = PakistanComputerizedNationalIdentityCard.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = PakistanComputerizedNationalIdentityCard.validate("§5202-1234567-1")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("352021234567", .length)
        expect("0520212345671", .structure)
    }
}
