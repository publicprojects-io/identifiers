# uganda-national-identification-number-with-swift

Validate the **National Identification Number (NIN)** of **Uganda** in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`uganda-national-identification-number`](https://github.com/publicprojects-io/uganda-national-identification-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

**Where to find it:** Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

| | |
|---|---|
| Country | Uganda, ISO 3166 code `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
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
    .package(url: "https://github.com/publicprojects-io/uganda-national-identification-number.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsUgandaNationalIdentificationNumber", package: "uganda-national-identification-number-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsUgandaNationalIdentificationNumber`; the module is named `PublicProjectsUgandaNationalIdentificationNumber` and the type `UgandaNationalIdentificationNumber`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsUgandaNationalIdentificationNumber

// A well-formed value passes.
UgandaNationalIdentificationNumber.validate("CM90123456ABCD") // nil
UgandaNationalIdentificationNumber.isValid("CM90123456ABCD") // true

// A malformed value fails with the rule it broke.
UgandaNationalIdentificationNumber.validate("§M90123456ABCD") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsUgandaNationalIdentificationNumber

let typed = "CM90123456ABCD"
if UgandaNationalIdentificationNumber.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsUgandaNationalIdentificationNumber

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

if let error = UgandaNationalIdentificationNumber.validate("§M90123456ABCD") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsUgandaNationalIdentificationNumber

let id = try UgandaNationalIdentificationNumber.parse("CM90123456ABCD")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// CM90123456ABCD
// stored 14 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsUgandaNationalIdentificationNumber

print(UgandaNationalIdentificationNumber.compact("CM90123456ABCD"))
// Prints:
// CM90123456ABCD
```

### 5. Check many values at once

```swift
import PublicProjectsUgandaNationalIdentificationNumber

let inputs = ["CM90123456ABCD", "§M90123456ABCD", ""]
let accepted = inputs.filter { UgandaNationalIdentificationNumber.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsUgandaNationalIdentificationNumber

do {
    _ = try UgandaNationalIdentificationNumber.parse("§M90123456ABCD")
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
| `CM90123456ABCD` | `nil` |
| `CM90123456ABC` | `.length` |
| `C190123456ABCD` | `.structure` |
| `CM9012345AABCD` | `.structure` |
| `CF85012345678X` | `nil` |
| `§M90123456ABCD` | `.characters` |

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Validation rules

Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§M90123456ABCD` |
| `.length` | too few or too many characters once separators are removed | `CM90123456ABC` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `C190123456ABCD` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UgandaNationalIdentificationNumber.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `UgandaNationalIdentificationNumber.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `UgandaNationalIdentificationNumber.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `UgandaNationalIdentificationNumber.parse(_ value: String) throws -> UgandaNationalIdentificationNumber` | Validate and keep the value; throws the `ErrorKind`. |
| `UgandaNationalIdentificationNumber.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `UgandaNationalIdentificationNumber` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `uganda-national-identification-number` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
