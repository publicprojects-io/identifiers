import Foundation
import XCTest
import PublicProjectsCeskoRodneCislo

final class CeskoRodneCisloTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("736028/5163", nil),
        ("710319/2745", nil),
        ("535319/123", nil),
        ("710319/2746", .checksum),
        ("711319/2745", .date),
        ("710319/123", .structure),
        ("71031927", .length),
        ("530101/123", nil),
        ("540101/123", .structure),
        ("047101/0012", nil),
        ("800101/0040", nil),
        ("010229/0016", .date),
        ("736028/5164", .checksum),
        ("§36028/5163", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(CeskoRodneCislo.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("736028/5163", nil)
        XCTAssertTrue(CeskoRodneCislo.isValid("736028/5163"))
        let id = try CeskoRodneCislo.parse("736028/5163")
        sameBytes(id.value, CeskoRodneCislo.compact("736028/5163"))
        sameBytes(id.value, "7360285163")
        sameBytes(id.description, id.value)
        XCTAssertEqual(CeskoRodneCislo("736028/5163"), id)
        XCTAssertEqual(CeskoRodneCislo(id.description), id)
        XCTAssertEqual(try CeskoRodneCislo.parse(CeskoRodneCislo.compact("736028/5163")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try CeskoRodneCislo.parse(CeskoRodneCislo.compact("736028/5163"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"7360285163\"]")
        XCTAssertEqual(try JSONDecoder().decode([CeskoRodneCislo].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([CeskoRodneCislo].self, from: Data("[\"§36028/5163\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(CeskoRodneCislo.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(CeskoRodneCislo(value) == nil, want != nil)
            do {
                let id = try CeskoRodneCislo.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, CeskoRodneCislo.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = CeskoRodneCislo.compact(value)
            sameBytes(CeskoRodneCislo.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("736028/5163".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = CeskoRodneCislo.validate(value)
                _ = CeskoRodneCislo.compact(value)
                _ = CeskoRodneCislo(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = CeskoRodneCislo.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = CeskoRodneCislo.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = CeskoRodneCislo.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = CeskoRodneCislo.validate("§36028/5163")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksNineDigitOverflowMonthAndMod11() {
        expect("530101/123", nil)
        expect("540101/123", .structure)
        expect("047101/0012", nil)
        expect("800101/0040", nil)
        expect("010229/0016", .date)
        expect("736028/5164", .checksum)
    }
}
