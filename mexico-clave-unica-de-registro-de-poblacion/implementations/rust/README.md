# mexico-clave-unica-de-registro-de-poblacion

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
mexico-clave-unica-de-registro-de-poblacion = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use mexico_clave_unica_de_registro_de_poblacion::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
assert!(is_valid("GODE561231HDFRRN00"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§ODE561231HDFRRN00"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

```rust
use mexico_clave_unica_de_registro_de_poblacion::validate;

let typed = "GODE561231HDFRRN00";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§ODE561231HDFRRN00").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`MexicoClaveUnicaDeRegistroDePoblacion` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use mexico_clave_unica_de_registro_de_poblacion::MexicoClaveUnicaDeRegistroDePoblacion;

fn record(id: &MexicoClaveUnicaDeRegistroDePoblacion) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: MexicoClaveUnicaDeRegistroDePoblacion = "GODE561231HDFRRN00".parse().unwrap();
assert_eq!(id.as_str(), "GODE561231HDFRRN00");
println!("{}", record(&id));
```

`MexicoClaveUnicaDeRegistroDePoblacion` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.

```rust
use mexico_clave_unica_de_registro_de_poblacion::compact;

assert_eq!(compact("GODE561231HDFRRN00"), "GODE561231HDFRRN00");
```

### 5. Check many values at once

```rust
use mexico_clave_unica_de_registro_de_poblacion::{is_valid, validate};

let inputs = ["GODE561231HDFRRN00", "§ODE561231HDFRRN00", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["GODE561231HDFRRN00"]);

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
| `GODE561231HDFRRN00` | `Ok(())` |
| `HEGG560427MVZRRL04` | `Ok(())` |
| `GODE561231HDFRRN0` | `Err(Error::Length)` |
| `0ODE561231HDFRRN00` | `Err(Error::Structure)` |
| `GODE560231HDFRRN00` | `Err(Error::Date)` |
| `AODE561231HDFRRN00` | `Err(Error::Checksum)` |
| `GODE560229XDFRRN04` | `Ok(())` |
| `GODE561231ÑDFRRN00` | `Err(Error::Structure)` |
| `GODE561231ZDFRRN00` | `Err(Error::Structure)` |
| `§ODE561231HDFRRN00` | `Err(Error::Characters)` |

```rust
use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};

assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
assert_eq!(validate("HEGG560427MVZRRL04"), Ok(()));
assert_eq!(validate("GODE561231HDFRRN0"), Err(Error::Length));
assert_eq!(validate("0ODE561231HDFRRN00"), Err(Error::Structure));
assert_eq!(validate("GODE560231HDFRRN00"), Err(Error::Date));
assert_eq!(validate("AODE561231HDFRRN00"), Err(Error::Checksum));
assert_eq!(validate("GODE560229XDFRRN04"), Ok(()));
assert_eq!(validate("GODE561231ÑDFRRN00"), Err(Error::Structure));
assert_eq!(validate("GODE561231ZDFRRN00"), Err(Error::Structure));
assert_eq!(validate("§ODE561231HDFRRN00"), Err(Error::Characters));
```

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `Error::Length` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `MexicoClaveUnicaDeRegistroDePoblacion` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
