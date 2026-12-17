# united-states-social-security-number-with-swift

Validate the **Social Security Number (SSN)** of **United States** in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/united-states-social-security-number.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsUnitedStatesSocialSecurityNumber", package: "united-states-social-security-number-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsUnitedStatesSocialSecurityNumber`; the module is named `PublicProjectsUnitedStatesSocialSecurityNumber` and the type `UnitedStatesSocialSecurityNumber`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

// A well-formed value passes.
UnitedStatesSocialSecurityNumber.validate("123-45-6789") // nil
UnitedStatesSocialSecurityNumber.isValid("123-45-6789") // true

// A malformed value fails with the rule it broke.
UnitedStatesSocialSecurityNumber.validate("§23-45-6789") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

let typed = "123-45-6789"
if UnitedStatesSocialSecurityNumber.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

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

if let error = UnitedStatesSocialSecurityNumber.validate("§23-45-6789") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

let id = try UnitedStatesSocialSecurityNumber.parse("123-45-6789")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 123456789
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

print(UnitedStatesSocialSecurityNumber.compact("123-45-6789"))
// Prints:
// 123456789
```

### 5. Check many values at once

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

let inputs = ["123-45-6789", "§23-45-6789", ""]
let accepted = inputs.filter { UnitedStatesSocialSecurityNumber.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsUnitedStatesSocialSecurityNumber

do {
    _ = try UnitedStatesSocialSecurityNumber.parse("§23-45-6789")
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
| `123-45-6789` | `nil` |
| `899-99-9999` | `nil` |
| `000-12-3456` | `.structure` |
| `666-12-3456` | `.structure` |
| `900-12-3456` | `.structure` |
| `123-00-6789` | `.structure` |
| `123-45-0000` | `.structure` |
| `123-45-678` | `.length` |
| `123-45-678x` | `.characters` |
| `000-45-6789` | `.structure` |
| `666-45-6789` | `.structure` |
| `900-45-6789` | `.structure` |
| `§23-45-6789` | `.characters` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `.length` | too few or too many characters once separators are removed | `123-45-678` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedStatesSocialSecurityNumber.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `UnitedStatesSocialSecurityNumber.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `UnitedStatesSocialSecurityNumber.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber.parse(_ value: String) throws -> UnitedStatesSocialSecurityNumber` | Validate and keep the value; throws the `ErrorKind`. |
| `UnitedStatesSocialSecurityNumber.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `UnitedStatesSocialSecurityNumber` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
