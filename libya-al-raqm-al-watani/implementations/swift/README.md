# libya-al-raqm-al-watani-with-swift

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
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
    .package(url: "https://github.com/publicprojects-io/libya-al-raqm-al-watani.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsLibyaAlRaqmAlWatani", package: "libya-al-raqm-al-watani-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsLibyaAlRaqmAlWatani`; the module is named `PublicProjectsLibyaAlRaqmAlWatani` and the type `LibyaAlRaqmAlWatani`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsLibyaAlRaqmAlWatani

// A well-formed value passes.
LibyaAlRaqmAlWatani.validate("119800012345") // nil
LibyaAlRaqmAlWatani.isValid("119800012345") // true

// A malformed value fails with the rule it broke.
LibyaAlRaqmAlWatani.validate("§19800012345") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsLibyaAlRaqmAlWatani

let typed = "119800012345"
if LibyaAlRaqmAlWatani.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsLibyaAlRaqmAlWatani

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

if let error = LibyaAlRaqmAlWatani.validate("§19800012345") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsLibyaAlRaqmAlWatani

let id = try LibyaAlRaqmAlWatani.parse("119800012345")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 119800012345
// stored 12 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsLibyaAlRaqmAlWatani

print(LibyaAlRaqmAlWatani.compact("119800012345"))
// Prints:
// 119800012345
```

### 5. Check many values at once

```swift
import PublicProjectsLibyaAlRaqmAlWatani

let inputs = ["119800012345", "§19800012345", ""]
let accepted = inputs.filter { LibyaAlRaqmAlWatani.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsLibyaAlRaqmAlWatani

do {
    _ = try LibyaAlRaqmAlWatani.parse("§19800012345")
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
| `119800012345` | `nil` |
| `11980001234` | `.length` |
| `319800012345` | `.structure` |
| `118800012345` | `.structure` |
| `220050012345` | `nil` |
| `§19800012345` | `.characters` |

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Validation rules

Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§19800012345` |
| `.length` | too few or too many characters once separators are removed | `11980001234` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `319800012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LibyaAlRaqmAlWatani.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `LibyaAlRaqmAlWatani.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `LibyaAlRaqmAlWatani.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `LibyaAlRaqmAlWatani.parse(_ value: String) throws -> LibyaAlRaqmAlWatani` | Validate and keep the value; throws the `ErrorKind`. |
| `LibyaAlRaqmAlWatani.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `LibyaAlRaqmAlWatani` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `libya-al-raqm-al-watani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
