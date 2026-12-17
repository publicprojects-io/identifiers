# norge-fodselsnummer-with-swift

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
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
    .package(url: "https://github.com/publicprojects-io/norge-fodselsnummer.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsNorgeFodselsnummer", package: "norge-fodselsnummer-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsNorgeFodselsnummer`; the module is named `PublicProjectsNorgeFodselsnummer` and the type `NorgeFodselsnummer`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsNorgeFodselsnummer

// A well-formed value passes.
NorgeFodselsnummer.validate("01010750160") // nil
NorgeFodselsnummer.isValid("01010750160") // true

// A malformed value fails with the rule it broke.
NorgeFodselsnummer.validate("§1010750160") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsNorgeFodselsnummer

let typed = "01010750160"
if NorgeFodselsnummer.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsNorgeFodselsnummer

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

if let error = NorgeFodselsnummer.validate("§1010750160") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsNorgeFodselsnummer

let id = try NorgeFodselsnummer.parse("01010750160")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 01010750160
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsNorgeFodselsnummer

print(NorgeFodselsnummer.compact("01010750160"))
// Prints:
// 01010750160
```

### 5. Check many values at once

```swift
import PublicProjectsNorgeFodselsnummer

let inputs = ["01010750160", "§1010750160", ""]
let accepted = inputs.filter { NorgeFodselsnummer.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsNorgeFodselsnummer

do {
    _ = try NorgeFodselsnummer.parse("§1010750160")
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
| `01010750160` | `nil` |
| `0101851000` | `.length` |
| `0101851000x` | `.characters` |
| `81010750160` | `.date` |
| `11010750160` | `.checksum` |
| `§1010750160` | `.characters` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `.length` | too few or too many characters once separators are removed | `0101851000` |
| `.date` | the embedded date of birth is not a real calendar date | `81010750160` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NorgeFodselsnummer.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `NorgeFodselsnummer.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `NorgeFodselsnummer.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `NorgeFodselsnummer.parse(_ value: String) throws -> NorgeFodselsnummer` | Validate and keep the value; throws the `ErrorKind`. |
| `NorgeFodselsnummer.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `NorgeFodselsnummer` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
