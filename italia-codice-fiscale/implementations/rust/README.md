# italia-codice-fiscale

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
italia-codice-fiscale = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use italia_codice_fiscale::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
assert!(is_valid("RSSMRA85T10A562S"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§SSMRA85T10A562S"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.

```rust
use italia_codice_fiscale::validate;

let typed = "RSSMRA85T10A562S";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use italia_codice_fiscale::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§SSMRA85T10A562S").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`ItaliaCodiceFiscale` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use italia_codice_fiscale::ItaliaCodiceFiscale;

fn record(id: &ItaliaCodiceFiscale) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: ItaliaCodiceFiscale = "RSSMRA85T10A562S".parse().unwrap();
assert_eq!(id.as_str(), "RSSMRA85T10A562S");
println!("{}", record(&id));
```

`ItaliaCodiceFiscale` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.

```rust
use italia_codice_fiscale::compact;

assert_eq!(compact("RSSMRA85T10A562S"), "RSSMRA85T10A562S");
```

### 5. Check many values at once

```rust
use italia_codice_fiscale::{is_valid, validate};

let inputs = ["RSSMRA85T10A562S", "§SSMRA85T10A562S", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["RSSMRA85T10A562S"]);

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
| `RSSMRA85T10A562S` | `Ok(())` |
| `RSSMRA85T10A562T` | `Err(Error::Checksum)` |
| `RSSMRA85F10A562S` | `Err(Error::Date)` |
| `RSSMRA85T32A562S` | `Err(Error::Date)` |
| `1SSMRA85T10A562S` | `Err(Error::Structure)` |
| `RSSMRA85T10A562` | `Err(Error::Length)` |
| `rssmra85t10a562s` | `Err(Error::Characters)` |
| `RSSMRA62B25E205I` | `Ok(())` |
| `RSSMRA62B25E205Y` | `Err(Error::Checksum)` |
| `RSSMRA85T50A562W` | `Ok(())` |
| `RSSMRA85T10A56NH` | `Ok(())` |
| `RSSMRA85G10A562S` | `Err(Error::Date)` |
| `RSSMRA85B70A562S` | `Err(Error::Date)` |
| `RSSMRA85T101562S` | `Err(Error::Structure)` |
| `§SSMRA85T10A562S` | `Err(Error::Characters)` |

```rust
use italia_codice_fiscale::{validate, Error};

assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
assert_eq!(validate("RSSMRA85T10A562T"), Err(Error::Checksum));
assert_eq!(validate("RSSMRA85F10A562S"), Err(Error::Date));
assert_eq!(validate("RSSMRA85T32A562S"), Err(Error::Date));
assert_eq!(validate("1SSMRA85T10A562S"), Err(Error::Structure));
assert_eq!(validate("RSSMRA85T10A562"), Err(Error::Length));
assert_eq!(validate("rssmra85t10a562s"), Err(Error::Characters));
assert_eq!(validate("RSSMRA62B25E205I"), Ok(()));
assert_eq!(validate("RSSMRA62B25E205Y"), Err(Error::Checksum));
assert_eq!(validate("RSSMRA85T50A562W"), Ok(()));
assert_eq!(validate("RSSMRA85T10A56NH"), Ok(()));
assert_eq!(validate("RSSMRA85G10A562S"), Err(Error::Date));
assert_eq!(validate("RSSMRA85B70A562S"), Err(Error::Date));
assert_eq!(validate("RSSMRA85T101562S"), Err(Error::Structure));
assert_eq!(validate("§SSMRA85T10A562S"), Err(Error::Characters));
```

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `Error::Length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
