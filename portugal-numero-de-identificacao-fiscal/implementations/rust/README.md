# portugal-numero-de-identificacao-fiscal

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
portugal-numero-de-identificacao-fiscal = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use portugal_numero_de_identificacao_fiscal::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("123456789"), Ok(()));
assert!(is_valid("123456789"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§23456789"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use portugal_numero_de_identificacao_fiscal::validate;

let typed = "123456789";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use portugal_numero_de_identificacao_fiscal::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§23456789").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`PortugalNumeroDeIdentificacaoFiscal` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use portugal_numero_de_identificacao_fiscal::PortugalNumeroDeIdentificacaoFiscal;

fn record(id: &PortugalNumeroDeIdentificacaoFiscal) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: PortugalNumeroDeIdentificacaoFiscal = "123456789".parse().unwrap();
assert_eq!(id.as_str(), "123456789");
println!("{}", record(&id));
```

`PortugalNumeroDeIdentificacaoFiscal` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use portugal_numero_de_identificacao_fiscal::compact;

assert_eq!(compact("123456789"), "123456789");
```

### 5. Check many values at once

```rust
use portugal_numero_de_identificacao_fiscal::{is_valid, validate};

let inputs = ["123456789", "§23456789", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["123456789"]);

let problems: Vec<String> = inputs
    .into_iter()
    .filter_map(|value| validate(value).err())
    .map(|error| error.to_string())
    .collect();
assert_eq!(problems.len(), 2);
```

## Examples

Every row below is a test in this crate.

| Input | Result |
|---|---|
| `123456789` | `Ok(())` |
| `123456788` | `Err(Error::Checksum)` |
| `12345678` | `Err(Error::Length)` |
| `12345678x` | `Err(Error::Characters)` |
| `200000080` | `Ok(())` |
| `200000020` | `Ok(())` |
| `123456780` | `Err(Error::Checksum)` |
| `§23456789` | `Err(Error::Characters)` |

```rust
use portugal_numero_de_identificacao_fiscal::{validate, Error};

assert_eq!(validate("123456789"), Ok(()));
assert_eq!(validate("123456788"), Err(Error::Checksum));
assert_eq!(validate("12345678"), Err(Error::Length));
assert_eq!(validate("12345678x"), Err(Error::Characters));
assert_eq!(validate("200000080"), Ok(()));
assert_eq!(validate("200000020"), Ok(()));
assert_eq!(validate("123456780"), Err(Error::Checksum));
assert_eq!(validate("§23456789"), Err(Error::Characters));
```

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `Error::Length` | too few or too many characters once separators are removed | `12345678` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
| `Error` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `Display` and `std::error::Error`. |

Full documentation is in the rustdoc: `cargo doc --open`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the rustdoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every `&str`, including empty strings and any Unicode; it
  never panics. A test feeds it multi-byte characters at every position.
- **Standalone.** The crate has no dependencies and shares no code with the other identifier
  crates in its family: it carries its own copy of every helper it uses.
- **Strict lints.** `unsafe` is forbidden; missing documentation and every Clippy pedantic lint
  are errors.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This crate never logs, stores or transmits anything, and its errors carry no part of
the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
