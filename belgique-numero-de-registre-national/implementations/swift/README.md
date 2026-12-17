# belgique-numero-de-registre-national-with-swift

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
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
    .package(url: "https://github.com/publicprojects-io/belgique-numero-de-registre-national.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsBelgiqueNumeroDeRegistreNational", package: "belgique-numero-de-registre-national-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsBelgiqueNumeroDeRegistreNational`; the module is named `PublicProjectsBelgiqueNumeroDeRegistreNational` and the type `BelgiqueNumeroDeRegistreNational`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

// A well-formed value passes.
BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28") // nil
BelgiqueNumeroDeRegistreNational.isValid("85.07.30-033.28") // true

// A malformed value fails with the rule it broke.
BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

let typed = "85.07.30-033.28"
if BelgiqueNumeroDeRegistreNational.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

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

if let error = BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

let id = try BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 85073003328
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

print(BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28"))
// Prints:
// 85073003328
```

### 5. Check many values at once

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

let inputs = ["85.07.30-033.28", "§5.07.30-033.28", ""]
let accepted = inputs.filter { BelgiqueNumeroDeRegistreNational.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsBelgiqueNumeroDeRegistreNational

do {
    _ = try BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")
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
| `85.07.30-033.28` | `nil` |
| `85.07.30-033.29` | `.checksum` |
| `85.19.30-033.28` | `.date` |
| `85.07.32-033.28` | `.date` |
| `85.07.30-000.28` | `.structure` |
| `85.07.30-033.2` | `.length` |
| `85.07.30-033.2x` | `.characters` |
| `20.01.01-001.37` | `nil` |
| `00.01.01-001.05` | `nil` |
| `85.27.30-033.71` | `nil` |
| `85.47.30-033.17` | `nil` |
| `85.00.00-001.38` | `nil` |
| `85.13.01-001.00` | `.date` |
| `85.07.30-000.61` | `.structure` |
| `§5.07.30-033.28` | `.characters` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `.length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `.date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BelgiqueNumeroDeRegistreNational.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `BelgiqueNumeroDeRegistreNational.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `BelgiqueNumeroDeRegistreNational.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational.parse(_ value: String) throws -> BelgiqueNumeroDeRegistreNational` | Validate and keep the value; throws the `ErrorKind`. |
| `BelgiqueNumeroDeRegistreNational.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
