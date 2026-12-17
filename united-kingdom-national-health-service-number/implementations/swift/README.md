# united-kingdom-national-health-service-number-with-swift

Validate the **National Health Service (NHS) Number** of **United Kingdom** in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`united-kingdom-national-health-service-number`](https://github.com/publicprojects-io/united-kingdom-national-health-service-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/united-kingdom-national-health-service-number.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsUnitedKingdomNationalHealthServiceNumber", package: "united-kingdom-national-health-service-number-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsUnitedKingdomNationalHealthServiceNumber`; the module is named `PublicProjectsUnitedKingdomNationalHealthServiceNumber` and the type `UnitedKingdomNationalHealthServiceNumber`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

// A well-formed value passes.
UnitedKingdomNationalHealthServiceNumber.validate("943 476 5919") // nil
UnitedKingdomNationalHealthServiceNumber.isValid("943 476 5919") // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalHealthServiceNumber.validate("§43 476 5919") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

let typed = "943 476 5919"
if UnitedKingdomNationalHealthServiceNumber.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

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

if let error = UnitedKingdomNationalHealthServiceNumber.validate("§43 476 5919") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

let id = try UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 9434765919
// stored 10 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

print(UnitedKingdomNationalHealthServiceNumber.compact("943 476 5919"))
// Prints:
// 9434765919
```

### 5. Check many values at once

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

let inputs = ["943 476 5919", "§43 476 5919", ""]
let accepted = inputs.filter { UnitedKingdomNationalHealthServiceNumber.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsUnitedKingdomNationalHealthServiceNumber

do {
    _ = try UnitedKingdomNationalHealthServiceNumber.parse("§43 476 5919")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `nil` |
| `9434765919` | `nil` |
| `943 476 5900` | `nil` |
| `999 999 9999` | `nil` |
| `943 476 5918` | `.checksum` |
| `943 476 5960` | `.checksum` |
| `943 476 591` | `.length` |
| `943 476 59190` | `.length` |
| `943 476 591X` | `.characters` |
| (empty string) | `.characters` |
| `9434765080` | `nil` |
| `9434765030` | `.checksum` |
| `9434765918` | `.checksum` |
| `§43 476 5919` | `.characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `.length` | too few or too many characters once separators are removed | `943 476 591` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalHealthServiceNumber.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `UnitedKingdomNationalHealthServiceNumber.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalHealthServiceNumber.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalHealthServiceNumber.parse(_ value: String) throws -> UnitedKingdomNationalHealthServiceNumber` | Validate and keep the value; throws the `ErrorKind`. |
| `UnitedKingdomNationalHealthServiceNumber.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `UnitedKingdomNationalHealthServiceNumber` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-health-service-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
