# hanguk-jumin-deungnok-beonho-with-swift

Validate the **Resident Registration Number (RRN)** of **South Korea** — 주민등록번호 (Jumin Deungnok Beonho) (한국 (Hanguk)) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`hanguk-jumin-deungnok-beonho`](https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

**Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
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
    .package(url: "https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsHangukJuminDeungnokBeonho", package: "hanguk-jumin-deungnok-beonho-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsHangukJuminDeungnokBeonho`; the module is named `PublicProjectsHangukJuminDeungnokBeonho` and the type `HangukJuminDeungnokBeonho`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsHangukJuminDeungnokBeonho

// A well-formed value passes.
HangukJuminDeungnokBeonho.validate("800101-1234567") // nil
HangukJuminDeungnokBeonho.isValid("800101-1234567") // true

// A malformed value fails with the rule it broke.
HangukJuminDeungnokBeonho.validate("§00101-1234567") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsHangukJuminDeungnokBeonho

let typed = "800101-1234567"
if HangukJuminDeungnokBeonho.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsHangukJuminDeungnokBeonho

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

if let error = HangukJuminDeungnokBeonho.validate("§00101-1234567") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsHangukJuminDeungnokBeonho

let id = try HangukJuminDeungnokBeonho.parse("800101-1234567")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 8001011234567
// stored 13 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsHangukJuminDeungnokBeonho

print(HangukJuminDeungnokBeonho.compact("800101-1234567"))
// Prints:
// 8001011234567
```

### 5. Check many values at once

```swift
import PublicProjectsHangukJuminDeungnokBeonho

let inputs = ["800101-1234567", "§00101-1234567", ""]
let accepted = inputs.filter { HangukJuminDeungnokBeonho.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsHangukJuminDeungnokBeonho

do {
    _ = try HangukJuminDeungnokBeonho.parse("§00101-1234567")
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
| `800101-1234567` | `nil` |
| `000229-3000000` | `nil` |
| `000229-1000000` | `.date` |
| `800101123456` | `.length` |
| `§00101-1234567` | `.characters` |

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§00101-1234567` |
| `.length` | too few or too many characters once separators are removed | `800101123456` |
| `.date` | the embedded date of birth is not a real calendar date | `000229-1000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `HangukJuminDeungnokBeonho.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `HangukJuminDeungnokBeonho.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `HangukJuminDeungnokBeonho.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `HangukJuminDeungnokBeonho.parse(_ value: String) throws -> HangukJuminDeungnokBeonho` | Validate and keep the value; throws the `ErrorKind`. |
| `HangukJuminDeungnokBeonho.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `HangukJuminDeungnokBeonho` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `hanguk-jumin-deungnok-beonho` for every input.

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

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- [Specification](spec/index.md)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
