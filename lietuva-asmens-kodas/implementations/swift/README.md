# lietuva-asmens-kodas-with-swift

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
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
    .package(url: "https://github.com/publicprojects-io/lietuva-asmens-kodas.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsLietuvaAsmensKodas", package: "lietuva-asmens-kodas-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsLietuvaAsmensKodas`; the module is named `PublicProjectsLietuvaAsmensKodas` and the type `LietuvaAsmensKodas`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsLietuvaAsmensKodas

// A well-formed value passes.
LietuvaAsmensKodas.validate("33309240064") // nil
LietuvaAsmensKodas.isValid("33309240064") // true

// A malformed value fails with the rule it broke.
LietuvaAsmensKodas.validate("§3309240064") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsLietuvaAsmensKodas

let typed = "33309240064"
if LietuvaAsmensKodas.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsLietuvaAsmensKodas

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

if let error = LietuvaAsmensKodas.validate("§3309240064") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsLietuvaAsmensKodas

let id = try LietuvaAsmensKodas.parse("33309240064")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 33309240064
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsLietuvaAsmensKodas

print(LietuvaAsmensKodas.compact("33309240064"))
// Prints:
// 33309240064
```

### 5. Check many values at once

```swift
import PublicProjectsLietuvaAsmensKodas

let inputs = ["33309240064", "§3309240064", ""]
let accepted = inputs.filter { LietuvaAsmensKodas.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsLietuvaAsmensKodas

do {
    _ = try LietuvaAsmensKodas.parse("§3309240064")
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
| `33309240064` | `nil` |
| `39001010841` | `nil` |
| `39001010590` | `nil` |
| `3900101000` | `.length` |
| `3900101000x` | `.characters` |
| `03309240064` | `.structure` |
| `33319240064` | `.date` |
| `13309240064` | `.checksum` |
| `§3309240064` | `.characters` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `.length` | too few or too many characters once separators are removed | `3900101000` |
| `.structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `.date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LietuvaAsmensKodas.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `LietuvaAsmensKodas.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `LietuvaAsmensKodas.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `LietuvaAsmensKodas.parse(_ value: String) throws -> LietuvaAsmensKodas` | Validate and keep the value; throws the `ErrorKind`. |
| `LietuvaAsmensKodas.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `LietuvaAsmensKodas` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
