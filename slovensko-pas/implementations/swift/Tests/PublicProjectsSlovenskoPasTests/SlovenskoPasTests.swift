import Foundation
import XCTest
import PublicProjectsSlovenskoPas

final class SlovenskoPasTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("AB1234567", nil),
        ("AB123456", .length),
        ("0B1234567", .structure),
        ("§B1234567", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SlovenskoPas.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("AB1234567", nil)
        XCTAssertTrue(SlovenskoPas.isValid("AB1234567"))
        let id = try SlovenskoPas.parse("AB1234567")
        sameBytes(id.value, SlovenskoPas.compact("AB1234567"))
        sameBytes(id.value, "AB1234567")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SlovenskoPas("AB1234567"), id)
        XCTAssertEqual(SlovenskoPas(id.description), id)
        XCTAssertEqual(try SlovenskoPas.parse(SlovenskoPas.compact("AB1234567")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SlovenskoPas.parse(SlovenskoPas.compact("AB1234567"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"AB1234567\"]")
        XCTAssertEqual(try JSONDecoder().decode([SlovenskoPas].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SlovenskoPas].self, from: Data("[\"§B1234567\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SlovenskoPas.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SlovenskoPas(value) == nil, want != nil)
            do {
                let id = try SlovenskoPas.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SlovenskoPas.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SlovenskoPas.compact(value)
            sameBytes(SlovenskoPas.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("AB1234567".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SlovenskoPas.validate(value)
                _ = SlovenskoPas.compact(value)
                _ = SlovenskoPas(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SlovenskoPas.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SlovenskoPas.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SlovenskoPas.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SlovenskoPas.validate("§B1234567")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("AB123456", .length)
        expect("0B1234567", .structure)
    }
}
