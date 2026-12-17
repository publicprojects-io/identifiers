# malaysia-kad-pengenalan-with-swift

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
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
    .package(url: "https://github.com/publicprojects-io/malaysia-kad-pengenalan.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsMalaysiaKadPengenalan", package: "malaysia-kad-pengenalan-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsMalaysiaKadPengenalan`; the module is named `PublicProjectsMalaysiaKadPengenalan` and the type `MalaysiaKadPengenalan`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsMalaysiaKadPengenalan

// A well-formed value passes.
MalaysiaKadPengenalan.validate("800101-14-5678") // nil
MalaysiaKadPengenalan.isValid("800101-14-5678") // true

// A malformed value fails with the rule it broke.
MalaysiaKadPengenalan.validate("§00101-14-5678") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsMalaysiaKadPengenalan

let typed = "800101-14-5678"
if MalaysiaKadPengenalan.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsMalaysiaKadPengenalan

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

if let error = MalaysiaKadPengenalan.validate("§00101-14-5678") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsMalaysiaKadPengenalan

let id = try MalaysiaKadPengenalan.parse("800101-14-5678")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 800101145678
// stored 12 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsMalaysiaKadPengenalan

print(MalaysiaKadPengenalan.compact("800101-14-5678"))
// Prints:
// 800101145678
```

### 5. Check many values at once

```swift
import PublicProjectsMalaysiaKadPengenalan

let inputs = ["800101-14-5678", "§00101-14-5678", ""]
let accepted = inputs.filter { MalaysiaKadPengenalan.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsMalaysiaKadPengenalan

do {
    _ = try MalaysiaKadPengenalan.parse("§00101-14-5678")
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
| `800101-14-5678` | `nil` |
| `801301-14-5678` | `.date` |
| `800431-14-5678` | `.date` |
| `800101-14-567` | `.length` |
| `800101-14-567x` | `.characters` |
| `990229-14-5678` | `nil` |
| `800230-14-5678` | `.date` |
| `§00101-14-5678` | `.characters` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `.length` | too few or too many characters once separators are removed | `800101-14-567` |
| `.date` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MalaysiaKadPengenalan.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `MalaysiaKadPengenalan.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `MalaysiaKadPengenalan.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `MalaysiaKadPengenalan.parse(_ value: String) throws -> MalaysiaKadPengenalan` | Validate and keep the value; throws the `ErrorKind`. |
| `MalaysiaKadPengenalan.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `MalaysiaKadPengenalan` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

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

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
