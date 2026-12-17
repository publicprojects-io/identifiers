# united-kingdom-national-insurance-number-with-swift

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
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
    .package(url: "https://github.com/publicprojects-io/united-kingdom-national-insurance-number.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsUnitedKingdomNationalInsuranceNumber", package: "united-kingdom-national-insurance-number-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsUnitedKingdomNationalInsuranceNumber`; the module is named `PublicProjectsUnitedKingdomNationalInsuranceNumber` and the type `UnitedKingdomNationalInsuranceNumber`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

// A well-formed value passes.
UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C") // nil
UnitedKingdomNationalInsuranceNumber.isValid("AB 12 34 56 C") // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalInsuranceNumber.validate("§B 12 34 56 C") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

let typed = "AB 12 34 56 C"
if UnitedKingdomNationalInsuranceNumber.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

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

if let error = UnitedKingdomNationalInsuranceNumber.validate("§B 12 34 56 C") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

let id = try UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// AB123456C
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

print(UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C"))
// Prints:
// AB123456C
```

### 5. Check many values at once

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

let inputs = ["AB 12 34 56 C", "§B 12 34 56 C", ""]
let accepted = inputs.filter { UnitedKingdomNationalInsuranceNumber.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsUnitedKingdomNationalInsuranceNumber

do {
    _ = try UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C")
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
| `AB 12 34 56 C` | `nil` |
| `JG103759A` | `nil` |
| `DA123456C` | `.structure` |
| `AO123456C` | `.structure` |
| `BG123456C` | `.structure` |
| `ZZ123456C` | `.structure` |
| `AB123456E` | `.structure` |
| `AB12345C` | `.length` |
| `AB123456A` | `nil` |
| `§B 12 34 56 C` | `.characters` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `.length` | too few or too many characters once separators are removed | `AB12345C` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalInsuranceNumber.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `UnitedKingdomNationalInsuranceNumber.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalInsuranceNumber.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber.parse(_ value: String) throws -> UnitedKingdomNationalInsuranceNumber` | Validate and keep the value; throws the `ErrorKind`. |
| `UnitedKingdomNationalInsuranceNumber.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
