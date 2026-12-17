# romania-cod-numeric-personal-with-swift

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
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
    .package(url: "https://github.com/publicprojects-io/romania-cod-numeric-personal.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsRomaniaCodNumericPersonal", package: "romania-cod-numeric-personal-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsRomaniaCodNumericPersonal`; the module is named `PublicProjectsRomaniaCodNumericPersonal` and the type `RomaniaCodNumericPersonal`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsRomaniaCodNumericPersonal

// A well-formed value passes.
RomaniaCodNumericPersonal.validate("1800101221144") // nil
RomaniaCodNumericPersonal.isValid("1800101221144") // true

// A malformed value fails with the rule it broke.
RomaniaCodNumericPersonal.validate("§800101221144") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsRomaniaCodNumericPersonal

let typed = "1800101221144"
if RomaniaCodNumericPersonal.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsRomaniaCodNumericPersonal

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

if let error = RomaniaCodNumericPersonal.validate("§800101221144") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsRomaniaCodNumericPersonal

let id = try RomaniaCodNumericPersonal.parse("1800101221144")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 1800101221144
// stored 13 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsRomaniaCodNumericPersonal

print(RomaniaCodNumericPersonal.compact("1800101221144"))
// Prints:
// 1800101221144
```

### 5. Check many values at once

```swift
import PublicProjectsRomaniaCodNumericPersonal

let inputs = ["1800101221144", "§800101221144", ""]
let accepted = inputs.filter { RomaniaCodNumericPersonal.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsRomaniaCodNumericPersonal

do {
    _ = try RomaniaCodNumericPersonal.parse("§800101221144")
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
| `1800101221144` | `nil` |
| `1800101221145` | `.checksum` |
| `1800101991144` | `.structure` |
| `1800231221144` | `.date` |
| `180010122114` | `.length` |
| `180010122114x` | `.characters` |
| `5000229510010` | `nil` |
| `7990229010012` | `nil` |
| `1800101010041` | `nil` |
| `0800101221144` | `.structure` |
| `1800101471144` | `.structure` |
| `3000229010010` | `.date` |
| `§800101221144` | `.characters` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `.length` | too few or too many characters once separators are removed | `180010122114` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `.date` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RomaniaCodNumericPersonal.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `RomaniaCodNumericPersonal.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `RomaniaCodNumericPersonal.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal.parse(_ value: String) throws -> RomaniaCodNumericPersonal` | Validate and keep the value; throws the `ErrorKind`. |
| `RomaniaCodNumericPersonal.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `RomaniaCodNumericPersonal` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
