# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-swift

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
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
    .package(url: "https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami", package: "ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami`; the module is named `PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` and the type `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

// A well-formed value passes.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("31234567890123") // nil
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid("31234567890123") // true

// A malformed value fails with the rule it broke.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

let typed = "31234567890123"
if OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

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

if let error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate("§1234567890123") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

let id = try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 31234567890123
// stored 14 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

print(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact("31234567890123"))
// Prints:
// 31234567890123
```

### 5. Check many values at once

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

let inputs = ["31234567890123", "§1234567890123", ""]
let accepted = inputs.filter { OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

do {
    _ = try OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("§1234567890123")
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
| `31234567890123` | `nil` |
| `3123456789012` | `.length` |
| `01234567890123` | `.structure` |
| `§1234567890123` | `.characters` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `.length` | too few or too many characters once separators are removed | `3123456789012` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse(_ value: String) throws -> OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | Validate and keep the value; throws the `ErrorKind`. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
