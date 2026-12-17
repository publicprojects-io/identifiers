# nederland-burgerservice-nummer-with-swift

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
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
    .package(url: "https://github.com/publicprojects-io/nederland-burgerservice-nummer.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsNederlandBurgerserviceNummer", package: "nederland-burgerservice-nummer-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsNederlandBurgerserviceNummer`; the module is named `PublicProjectsNederlandBurgerserviceNummer` and the type `NederlandBurgerserviceNummer`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsNederlandBurgerserviceNummer

// A well-formed value passes.
NederlandBurgerserviceNummer.validate("111222333") // nil
NederlandBurgerserviceNummer.isValid("111222333") // true

// A malformed value fails with the rule it broke.
NederlandBurgerserviceNummer.validate("§11222333") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsNederlandBurgerserviceNummer

let typed = "111222333"
if NederlandBurgerserviceNummer.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsNederlandBurgerserviceNummer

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

if let error = NederlandBurgerserviceNummer.validate("§11222333") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsNederlandBurgerserviceNummer

let id = try NederlandBurgerserviceNummer.parse("111222333")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 111222333
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsNederlandBurgerserviceNummer

print(NederlandBurgerserviceNummer.compact("111222333"))
// Prints:
// 111222333
```

### 5. Check many values at once

```swift
import PublicProjectsNederlandBurgerserviceNummer

let inputs = ["111222333", "§11222333", ""]
let accepted = inputs.filter { NederlandBurgerserviceNummer.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsNederlandBurgerserviceNummer

do {
    _ = try NederlandBurgerserviceNummer.parse("§11222333")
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
| `111222333` | `nil` |
| `111222334` | `.checksum` |
| `000000000` | `.checksum` |
| `11122233` | `.length` |
| `11122233a` | `.characters` |
| `§11222333` | `.characters` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `.length` | too few or too many characters once separators are removed | `11122233` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NederlandBurgerserviceNummer.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `NederlandBurgerserviceNummer.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `NederlandBurgerserviceNummer.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer.parse(_ value: String) throws -> NederlandBurgerserviceNummer` | Validate and keep the value; throws the `ErrorKind`. |
| `NederlandBurgerserviceNummer.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `NederlandBurgerserviceNummer` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
