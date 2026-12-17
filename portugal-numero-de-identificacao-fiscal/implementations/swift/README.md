# portugal-numero-de-identificacao-fiscal-with-swift

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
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
    .package(url: "https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsPortugalNumeroDeIdentificacaoFiscal", package: "portugal-numero-de-identificacao-fiscal-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsPortugalNumeroDeIdentificacaoFiscal`; the module is named `PublicProjectsPortugalNumeroDeIdentificacaoFiscal` and the type `PortugalNumeroDeIdentificacaoFiscal`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

// A well-formed value passes.
PortugalNumeroDeIdentificacaoFiscal.validate("123456789") // nil
PortugalNumeroDeIdentificacaoFiscal.isValid("123456789") // true

// A malformed value fails with the rule it broke.
PortugalNumeroDeIdentificacaoFiscal.validate("§23456789") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

let typed = "123456789"
if PortugalNumeroDeIdentificacaoFiscal.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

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

if let error = PortugalNumeroDeIdentificacaoFiscal.validate("§23456789") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

let id = try PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 123456789
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

print(PortugalNumeroDeIdentificacaoFiscal.compact("123456789"))
// Prints:
// 123456789
```

### 5. Check many values at once

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

let inputs = ["123456789", "§23456789", ""]
let accepted = inputs.filter { PortugalNumeroDeIdentificacaoFiscal.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsPortugalNumeroDeIdentificacaoFiscal

do {
    _ = try PortugalNumeroDeIdentificacaoFiscal.parse("§23456789")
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
| `123456789` | `nil` |
| `123456788` | `.checksum` |
| `12345678` | `.length` |
| `12345678x` | `.characters` |
| `200000080` | `nil` |
| `200000020` | `nil` |
| `123456780` | `.checksum` |
| `§23456789` | `.characters` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `.length` | too few or too many characters once separators are removed | `12345678` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PortugalNumeroDeIdentificacaoFiscal.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `PortugalNumeroDeIdentificacaoFiscal.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `PortugalNumeroDeIdentificacaoFiscal.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal.parse(_ value: String) throws -> PortugalNumeroDeIdentificacaoFiscal` | Validate and keep the value; throws the `ErrorKind`. |
| `PortugalNumeroDeIdentificacaoFiscal.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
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
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
