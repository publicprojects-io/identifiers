# argentina-codigo-unico-de-identificacion-laboral-with-swift

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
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
    .package(url: "https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral", package: "argentina-codigo-unico-de-identificacion-laboral-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral`; the module is named `PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral` and the type `ArgentinaCodigoUnicoDeIdentificacionLaboral`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

// A well-formed value passes.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6") // nil
ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid("20-12345678-6") // true

// A malformed value fails with the rule it broke.
ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

let typed = "20-12345678-6"
if ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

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

if let error = ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

let id = try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 20123456786
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

print(ArgentinaCodigoUnicoDeIdentificacionLaboral.compact("20-12345678-6"))
// Prints:
// 20123456786
```

### 5. Check many values at once

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

let inputs = ["20-12345678-6", "§0-12345678-6", ""]
let accepted = inputs.filter { ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral

do {
    _ = try ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6")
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
| `20-12345678-6` | `nil` |
| `2012345678` | `.length` |
| `00123456786` | `.structure` |
| `30123456786` | `.checksum` |
| `§0-12345678-6` | `.characters` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `.length` | too few or too many characters once separators are removed | `2012345678` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(_ value: String) throws -> ArgentinaCodigoUnicoDeIdentificacionLaboral` | Validate and keep the value; throws the `ErrorKind`. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
