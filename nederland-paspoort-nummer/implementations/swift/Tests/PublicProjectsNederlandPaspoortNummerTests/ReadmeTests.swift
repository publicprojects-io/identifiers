// The README's code examples, run as tests (with checked output) so that the README cannot
// drift from the code. Generated from the same snippets as the README; `print` is captured.
import XCTest
import PublicProjectsNederlandPaspoortNummer

final class ReadmeTests: XCTestCase {
    // README: 1. Validate what the user typed
    func testValidate() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        let typed = "SPECI2014"
        if NederlandPaspoortNummer.validate(typed) == nil {
            // Accept the value.
            print("accepted")
        }

        XCTAssertEqual(output.joined(separator: "\n"), "accepted")
    }

    // README: 2. Tell the user what is wrong
    func testMessage() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        func message(_ error: ErrorKind) -> String {
            switch error {
            case .characters:
                return "This number contains characters that are not allowed."
            case .length:
                return "This number has the wrong number of characters."
            case .checksum:
                return "This number looks mistyped: its check digit does not match."
            case .date:
                return "The date of birth in this number is not a real date."
            case .structure:
                return "This number does not follow the issuing rules."
            }
        }

        if let error = NederlandPaspoortNummer.validate("§PECI2014") {
            print(message(error))
        }

        XCTAssertEqual(output.joined(separator: "\n"), "This number contains characters that are not allowed.")
    }

    // README: 3. Keep the validated value
    func testParse() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        let id = try NederlandPaspoortNummer.parse("SPECI2014")
        print(id)
        print("stored \(id.value.count) characters")

        XCTAssertEqual(output.joined(separator: "\n"), "SPECI2014\nstored 9 characters")
    }

    // README: 4. Normalize before storing
    func testCompact() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        print(NederlandPaspoortNummer.compact("SPECI2014"))

        XCTAssertEqual(output.joined(separator: "\n"), "SPECI2014")
    }

    // README: 5. Check many values at once
    func testMany() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        let inputs = ["SPECI2014", "§PECI2014", ""]
        let accepted = inputs.filter { NederlandPaspoortNummer.isValid($0) }
        print(accepted.count, inputs.count - accepted.count)

        XCTAssertEqual(output.joined(separator: "\n"), "1 2")
    }

    // README: 6. Catch an invalid value
    func testErrors() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        do {
            _ = try NederlandPaspoortNummer.parse("§PECI2014")
        } catch {
            print(error as? ErrorKind == .characters)
            print(error)
        }

        XCTAssertEqual(output.joined(separator: "\n"), "true\ncharacters that cannot appear in this identifier")
    }
}
