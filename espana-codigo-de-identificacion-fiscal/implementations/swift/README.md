# espana-codigo-de-identificacion-fiscal-with-swift

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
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
    .package(url: "https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsEspanaCodigoDeIdentificacionFiscal", package: "espana-codigo-de-identificacion-fiscal-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsEspanaCodigoDeIdentificacionFiscal`; the module is named `PublicProjectsEspanaCodigoDeIdentificacionFiscal` and the type `EspanaCodigoDeIdentificacionFiscal`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

// A well-formed value passes.
EspanaCodigoDeIdentificacionFiscal.validate("12345678Z") // nil
EspanaCodigoDeIdentificacionFiscal.isValid("12345678Z") // true

// A malformed value fails with the rule it broke.
EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

let typed = "12345678Z"
if EspanaCodigoDeIdentificacionFiscal.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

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

if let error = EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

let id = try EspanaCodigoDeIdentificacionFiscal.parse("12345678Z")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 12345678Z
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

print(EspanaCodigoDeIdentificacionFiscal.compact("12345678Z"))
// Prints:
// 12345678Z
```

### 5. Check many values at once

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

let inputs = ["12345678Z", "§2345678Z", ""]
let accepted = inputs.filter { EspanaCodigoDeIdentificacionFiscal.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsEspanaCodigoDeIdentificacionFiscal

do {
    _ = try EspanaCodigoDeIdentificacionFiscal.parse("§2345678Z")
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
| `12345678Z` | `nil` |
| `00000000T` | `nil` |
| `00000022E` | `nil` |
| `12345678A` | `.checksum` |
| `12345678U` | `.checksum` |
| `1234567Z` | `.length` |
| `12345678z` | `.characters` |
| `X2345678Z` | `.structure` |
| `99111222J` | `nil` |
| `99111222M` | `.checksum` |
| `§2345678Z` | `.characters` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `.length` | too few or too many characters once separators are removed | `1234567Z` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EspanaCodigoDeIdentificacionFiscal.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `EspanaCodigoDeIdentificacionFiscal.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `EspanaCodigoDeIdentificacionFiscal.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `EspanaCodigoDeIdentificacionFiscal.parse(_ value: String) throws -> EspanaCodigoDeIdentificacionFiscal` | Validate and keep the value; throws the `ErrorKind`. |
| `EspanaCodigoDeIdentificacionFiscal.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `EspanaCodigoDeIdentificacionFiscal` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
