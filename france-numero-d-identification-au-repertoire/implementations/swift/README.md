# france-numero-d-identification-au-repertoire-with-swift

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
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
    .package(url: "https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsFranceNumeroDIdentificationAuRepertoire", package: "france-numero-d-identification-au-repertoire-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsFranceNumeroDIdentificationAuRepertoire`; the module is named `PublicProjectsFranceNumeroDIdentificationAuRepertoire` and the type `FranceNumeroDIdentificationAuRepertoire`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

// A well-formed value passes.
FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38") // nil
FranceNumeroDIdentificationAuRepertoire.isValid("2 55 08 14 168 025 38") // true

// A malformed value fails with the rule it broke.
FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

let typed = "2 55 08 14 168 025 38"
if FranceNumeroDIdentificationAuRepertoire.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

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

if let error = FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

let id = try FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 255081416802538
// stored 15 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

print(FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38"))
// Prints:
// 255081416802538
```

### 5. Check many values at once

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

let inputs = ["2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""]
let accepted = inputs.filter { FranceNumeroDIdentificationAuRepertoire.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsFranceNumeroDIdentificationAuRepertoire

do {
    _ = try FranceNumeroDIdentificationAuRepertoire.parse("§ 55 08 14 168 025 38")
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
| `2 55 08 14 168 025 38` | `nil` |
| `185072C12345600` | `.characters` |
| `1850775123456` | `.length` |
| `1850775123456x1` | `.characters` |
| `A55081416802538` | `.structure` |
| `055081416802538` | `.checksum` |
| `§ 55 08 14 168 025 38` | `.characters` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `.length` | too few or too many characters once separators are removed | `1850775123456` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `FranceNumeroDIdentificationAuRepertoire.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `FranceNumeroDIdentificationAuRepertoire.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `FranceNumeroDIdentificationAuRepertoire.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire.parse(_ value: String) throws -> FranceNumeroDIdentificationAuRepertoire` | Validate and keep the value; throws the `ErrorKind`. |
| `FranceNumeroDIdentificationAuRepertoire.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
