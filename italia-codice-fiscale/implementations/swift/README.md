# italia-codice-fiscale-with-swift

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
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
    .package(url: "https://github.com/publicprojects-io/italia-codice-fiscale.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsItaliaCodiceFiscale", package: "italia-codice-fiscale-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsItaliaCodiceFiscale`; the module is named `PublicProjectsItaliaCodiceFiscale` and the type `ItaliaCodiceFiscale`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsItaliaCodiceFiscale

// A well-formed value passes.
ItaliaCodiceFiscale.validate("RSSMRA85T10A562S") // nil
ItaliaCodiceFiscale.isValid("RSSMRA85T10A562S") // true

// A malformed value fails with the rule it broke.
ItaliaCodiceFiscale.validate("§SSMRA85T10A562S") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsItaliaCodiceFiscale

let typed = "RSSMRA85T10A562S"
if ItaliaCodiceFiscale.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsItaliaCodiceFiscale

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

if let error = ItaliaCodiceFiscale.validate("§SSMRA85T10A562S") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsItaliaCodiceFiscale

let id = try ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// RSSMRA85T10A562S
// stored 16 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsItaliaCodiceFiscale

print(ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"))
// Prints:
// RSSMRA85T10A562S
```

### 5. Check many values at once

```swift
import PublicProjectsItaliaCodiceFiscale

let inputs = ["RSSMRA85T10A562S", "§SSMRA85T10A562S", ""]
let accepted = inputs.filter { ItaliaCodiceFiscale.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsItaliaCodiceFiscale

do {
    _ = try ItaliaCodiceFiscale.parse("§SSMRA85T10A562S")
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
| `RSSMRA85T10A562S` | `nil` |
| `RSSMRA85T10A562T` | `.checksum` |
| `RSSMRA85F10A562S` | `.date` |
| `RSSMRA85T32A562S` | `.date` |
| `1SSMRA85T10A562S` | `.structure` |
| `RSSMRA85T10A562` | `.length` |
| `rssmra85t10a562s` | `.characters` |
| `RSSMRA62B25E205I` | `nil` |
| `RSSMRA62B25E205Y` | `.checksum` |
| `RSSMRA85T50A562W` | `nil` |
| `RSSMRA85T10A56NH` | `nil` |
| `RSSMRA85G10A562S` | `.date` |
| `RSSMRA85B70A562S` | `.date` |
| `RSSMRA85T101562S` | `.structure` |
| `§SSMRA85T10A562S` | `.characters` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `.length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `.date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ItaliaCodiceFiscale.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `ItaliaCodiceFiscale.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `ItaliaCodiceFiscale.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale.parse(_ value: String) throws -> ItaliaCodiceFiscale` | Validate and keep the value; throws the `ErrorKind`. |
| `ItaliaCodiceFiscale.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `ItaliaCodiceFiscale` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
