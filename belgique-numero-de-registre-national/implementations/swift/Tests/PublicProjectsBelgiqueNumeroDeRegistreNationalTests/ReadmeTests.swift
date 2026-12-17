// The README's code examples, run as tests (with checked output) so that the README cannot
// drift from the code. Generated from the same snippets as the README; `print` is captured.
import XCTest
import PublicProjectsBelgiqueNumeroDeRegistreNational

final class ReadmeTests: XCTestCase {
    // README: 1. Validate what the user typed
    func testValidate() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        let typed = "85.07.30-033.28"
        if BelgiqueNumeroDeRegistreNational.validate(typed) == nil {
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

        if let error = BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28") {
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

        let id = try BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
        print(id)
        print("stored \(id.value.count) characters")

        XCTAssertEqual(output.joined(separator: "\n"), "85073003328\nstored 11 characters")
    }

    // README: 4. Normalize before storing
    func testCompact() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        print(BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"))

        XCTAssertEqual(output.joined(separator: "\n"), "85073003328")
    }

    // README: 5. Check many values at once
    func testMany() throws {
        var output: [String] = []
        func print(_ items: Any...) {
            output.append(items.map { "\($0)" }.joined(separator: " "))
        }

        let inputs = ["85.07.30-033.28", "§5.07.30-033.28", ""]
        let accepted = inputs.filter { BelgiqueNumeroDeRegistreNational.isValid($0) }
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
            _ = try BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")
        } catch {
            print(error as? ErrorKind == .characters)
            print(error)
        }

        XCTAssertEqual(output.joined(separator: "\n"), "true\ncharacters that cannot appear in this identifier")
    }
}
