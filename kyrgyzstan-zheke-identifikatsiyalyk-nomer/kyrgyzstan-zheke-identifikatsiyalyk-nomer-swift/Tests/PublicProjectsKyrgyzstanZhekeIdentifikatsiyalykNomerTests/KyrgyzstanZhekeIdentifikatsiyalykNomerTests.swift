import Foundation
import XCTest
import PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomer

final class KyrgyzstanZhekeIdentifikatsiyalykNomerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("21501199010012", nil),
        ("2150119901001", .length),
        ("01501199010012", .structure),
        ("23002199010012", .date),
        ("12902200050011", nil),
        ("§1501199010012", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("21501199010012", nil)
        XCTAssertTrue(KyrgyzstanZhekeIdentifikatsiyalykNomer.isValid("21501199010012"))
        let id = try KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012")
        sameBytes(id.value, KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012"))
        sameBytes(id.value, "21501199010012")
        sameBytes(id.description, id.value)
        XCTAssertEqual(KyrgyzstanZhekeIdentifikatsiyalykNomer("21501199010012"), id)
        XCTAssertEqual(KyrgyzstanZhekeIdentifikatsiyalykNomer(id.description), id)
        XCTAssertEqual(try KyrgyzstanZhekeIdentifikatsiyalykNomer.parse(KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try KyrgyzstanZhekeIdentifikatsiyalykNomer.parse(KyrgyzstanZhekeIdentifikatsiyalykNomer.compact("21501199010012"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"21501199010012\"]")
        XCTAssertEqual(try JSONDecoder().decode([KyrgyzstanZhekeIdentifikatsiyalykNomer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([KyrgyzstanZhekeIdentifikatsiyalykNomer].self, from: Data("[\"§1501199010012\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(KyrgyzstanZhekeIdentifikatsiyalykNomer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(KyrgyzstanZhekeIdentifikatsiyalykNomer(value) == nil, want != nil)
            do {
                let id = try KyrgyzstanZhekeIdentifikatsiyalykNomer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, KyrgyzstanZhekeIdentifikatsiyalykNomer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = KyrgyzstanZhekeIdentifikatsiyalykNomer.compact(value)
            sameBytes(KyrgyzstanZhekeIdentifikatsiyalykNomer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("21501199010012".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(value)
                _ = KyrgyzstanZhekeIdentifikatsiyalykNomer.compact(value)
                _ = KyrgyzstanZhekeIdentifikatsiyalykNomer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = KyrgyzstanZhekeIdentifikatsiyalykNomer.validate("§1501199010012")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("2150119901001", .length)
        expect("01501199010012", .structure)
        expect("23002199010012", .date)
        expect("12902200050011", nil)
    }
}
