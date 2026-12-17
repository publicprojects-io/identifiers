# cesko-rodne-cislo-with-swift

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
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
    .package(url: "https://github.com/publicprojects-io/cesko-rodne-cislo.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsCeskoRodneCislo", package: "cesko-rodne-cislo-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsCeskoRodneCislo`; the module is named `PublicProjectsCeskoRodneCislo` and the type `CeskoRodneCislo`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsCeskoRodneCislo

// A well-formed value passes.
CeskoRodneCislo.validate("736028/5163") // nil
CeskoRodneCislo.isValid("736028/5163") // true

// A malformed value fails with the rule it broke.
CeskoRodneCislo.validate("§36028/5163") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsCeskoRodneCislo

let typed = "736028/5163"
if CeskoRodneCislo.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsCeskoRodneCislo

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

if let error = CeskoRodneCislo.validate("§36028/5163") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsCeskoRodneCislo

let id = try CeskoRodneCislo.parse("736028/5163")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 7360285163
// stored 10 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsCeskoRodneCislo

print(CeskoRodneCislo.compact("736028/5163"))
// Prints:
// 7360285163
```

### 5. Check many values at once

```swift
import PublicProjectsCeskoRodneCislo

let inputs = ["736028/5163", "§36028/5163", ""]
let accepted = inputs.filter { CeskoRodneCislo.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsCeskoRodneCislo

do {
    _ = try CeskoRodneCislo.parse("§36028/5163")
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
| `736028/5163` | `nil` |
| `710319/2745` | `nil` |
| `535319/123` | `nil` |
| `710319/2746` | `.checksum` |
| `711319/2745` | `.date` |
| `710319/123` | `.structure` |
| `71031927` | `.length` |
| `530101/123` | `nil` |
| `540101/123` | `.structure` |
| `047101/0012` | `nil` |
| `800101/0040` | `nil` |
| `010229/0016` | `.date` |
| `736028/5164` | `.checksum` |
| `§36028/5163` | `.characters` |

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `.length` | too few or too many characters once separators are removed | `71031927` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `.date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CeskoRodneCislo.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `CeskoRodneCislo.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `CeskoRodneCislo.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `CeskoRodneCislo.parse(_ value: String) throws -> CeskoRodneCislo` | Validate and keep the value; throws the `ErrorKind`. |
| `CeskoRodneCislo.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `CeskoRodneCislo` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `cesko-rodne-cislo` for every input.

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
