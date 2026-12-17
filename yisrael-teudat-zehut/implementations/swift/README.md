# yisrael-teudat-zehut-with-swift

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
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
    .package(url: "https://github.com/publicprojects-io/yisrael-teudat-zehut.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsYisraelTeudatZehut", package: "yisrael-teudat-zehut-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsYisraelTeudatZehut`; the module is named `PublicProjectsYisraelTeudatZehut` and the type `YisraelTeudatZehut`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsYisraelTeudatZehut

// A well-formed value passes.
YisraelTeudatZehut.validate("000000018") // nil
YisraelTeudatZehut.isValid("000000018") // true

// A malformed value fails with the rule it broke.
YisraelTeudatZehut.validate("§00000018") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsYisraelTeudatZehut

let typed = "000000018"
if YisraelTeudatZehut.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsYisraelTeudatZehut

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

if let error = YisraelTeudatZehut.validate("§00000018") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsYisraelTeudatZehut

let id = try YisraelTeudatZehut.parse("000000018")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 000000018
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsYisraelTeudatZehut

print(YisraelTeudatZehut.compact("000000018"))
// Prints:
// 000000018
```

### 5. Check many values at once

```swift
import PublicProjectsYisraelTeudatZehut

let inputs = ["000000018", "§00000018", ""]
let accepted = inputs.filter { YisraelTeudatZehut.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsYisraelTeudatZehut

do {
    _ = try YisraelTeudatZehut.parse("§00000018")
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
| `000000018` | `nil` |
| `123456782` | `nil` |
| `123456783` | `.checksum` |
| `18` | `.length` |
| `12345678x` | `.characters` |
| `000000019` | `.checksum` |
| `§00000018` | `.characters` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `.length` | too few or too many characters once separators are removed | `18` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `YisraelTeudatZehut.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `YisraelTeudatZehut.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `YisraelTeudatZehut.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut.parse(_ value: String) throws -> YisraelTeudatZehut` | Validate and keep the value; throws the `ErrorKind`. |
| `YisraelTeudatZehut.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `YisraelTeudatZehut` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
