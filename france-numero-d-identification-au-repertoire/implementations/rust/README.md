# france-numero-d-identification-au-repertoire

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
france-numero-d-identification-au-repertoire = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use france_numero_d_identification_au_repertoire::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
assert!(is_valid("2 55 08 14 168 025 38"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§ 55 08 14 168 025 38"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing else is touched.

```rust
use france_numero_d_identification_au_repertoire::validate;

let typed = "2 55 08 14 168 025 38";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use france_numero_d_identification_au_repertoire::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§ 55 08 14 168 025 38").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`FranceNumeroDIdentificationAuRepertoire` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use france_numero_d_identification_au_repertoire::FranceNumeroDIdentificationAuRepertoire;

fn record(id: &FranceNumeroDIdentificationAuRepertoire) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: FranceNumeroDIdentificationAuRepertoire = "2 55 08 14 168 025 38".parse().unwrap();
assert_eq!(id.as_str(), "255081416802538");
println!("{}", record(&id));
```

`FranceNumeroDIdentificationAuRepertoire` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing else is touched.

```rust
use france_numero_d_identification_au_repertoire::compact;

assert_eq!(compact("2 55 08 14 168 025 38"), "255081416802538");
```

### 5. Check many values at once

```rust
use france_numero_d_identification_au_repertoire::{is_valid, validate};

let inputs = ["2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["2 55 08 14 168 025 38"]);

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
| `2 55 08 14 168 025 38` | `Ok(())` |
| `185072C12345600` | `Err(Error::Characters)` |
| `1850775123456` | `Err(Error::Length)` |
| `1850775123456x1` | `Err(Error::Characters)` |
| `A55081416802538` | `Err(Error::Structure)` |
| `055081416802538` | `Err(Error::Checksum)` |
| `§ 55 08 14 168 025 38` | `Err(Error::Characters)` |

```rust
use france_numero_d_identification_au_repertoire::{validate, Error};

assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
assert_eq!(validate("185072C12345600"), Err(Error::Characters));
assert_eq!(validate("1850775123456"), Err(Error::Length));
assert_eq!(validate("1850775123456x1"), Err(Error::Characters));
assert_eq!(validate("A55081416802538"), Err(Error::Structure));
assert_eq!(validate("055081416802538"), Err(Error::Checksum));
assert_eq!(validate("§ 55 08 14 168 025 38"), Err(Error::Characters));
```

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `Error::Length` | too few or too many characters once separators are removed | `1850775123456` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
