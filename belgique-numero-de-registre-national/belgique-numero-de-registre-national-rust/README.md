# belgique-numero-de-registre-national

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
belgique-numero-de-registre-national = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use belgique_numero_de_registre_national::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("85.07.30-033.28"), Ok(()));
assert!(is_valid("85.07.30-033.28"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§5.07.30-033.28"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use belgique_numero_de_registre_national::validate;

let typed = "85.07.30-033.28";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use belgique_numero_de_registre_national::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§5.07.30-033.28").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`BelgiqueNumeroDeRegistreNational` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use belgique_numero_de_registre_national::BelgiqueNumeroDeRegistreNational;

fn record(id: &BelgiqueNumeroDeRegistreNational) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: BelgiqueNumeroDeRegistreNational = "85.07.30-033.28".parse().unwrap();
assert_eq!(id.as_str(), "85073003328");
println!("{}", record(&id));
```

`BelgiqueNumeroDeRegistreNational` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use belgique_numero_de_registre_national::compact;

assert_eq!(compact("85.07.30-033.28"), "85073003328");
```

### 5. Check many values at once

```rust
use belgique_numero_de_registre_national::{is_valid, validate};

let inputs = ["85.07.30-033.28", "§5.07.30-033.28", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["85.07.30-033.28"]);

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
| `85.07.30-033.28` | `Ok(())` |
| `85.07.30-033.29` | `Err(Error::Checksum)` |
| `85.19.30-033.28` | `Err(Error::Date)` |
| `85.07.32-033.28` | `Err(Error::Date)` |
| `85.07.30-000.28` | `Err(Error::Structure)` |
| `85.07.30-033.2` | `Err(Error::Length)` |
| `85.07.30-033.2x` | `Err(Error::Characters)` |
| `20.01.01-001.37` | `Ok(())` |
| `00.01.01-001.05` | `Ok(())` |
| `85.27.30-033.71` | `Ok(())` |
| `85.47.30-033.17` | `Ok(())` |
| `85.00.00-001.38` | `Ok(())` |
| `85.13.01-001.00` | `Err(Error::Date)` |
| `85.07.30-000.61` | `Err(Error::Structure)` |
| `§5.07.30-033.28` | `Err(Error::Characters)` |

```rust
use belgique_numero_de_registre_national::{validate, Error};

assert_eq!(validate("85.07.30-033.28"), Ok(()));
assert_eq!(validate("85.07.30-033.29"), Err(Error::Checksum));
assert_eq!(validate("85.19.30-033.28"), Err(Error::Date));
assert_eq!(validate("85.07.32-033.28"), Err(Error::Date));
assert_eq!(validate("85.07.30-000.28"), Err(Error::Structure));
assert_eq!(validate("85.07.30-033.2"), Err(Error::Length));
assert_eq!(validate("85.07.30-033.2x"), Err(Error::Characters));
assert_eq!(validate("20.01.01-001.37"), Ok(()));
assert_eq!(validate("00.01.01-001.05"), Ok(()));
assert_eq!(validate("85.27.30-033.71"), Ok(()));
assert_eq!(validate("85.47.30-033.17"), Ok(()));
assert_eq!(validate("85.00.00-001.38"), Ok(()));
assert_eq!(validate("85.13.01-001.00"), Err(Error::Date));
assert_eq!(validate("85.07.30-000.61"), Err(Error::Structure));
assert_eq!(validate("§5.07.30-033.28"), Err(Error::Characters));
```

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `Error::Length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
