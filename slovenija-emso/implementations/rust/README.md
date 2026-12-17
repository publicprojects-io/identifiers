# slovenija-emso

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
slovenija-emso = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use slovenija_emso::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("0101006500006"), Ok(()));
assert!(is_valid("0101006500006"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§101006500006"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use slovenija_emso::validate;

let typed = "0101006500006";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use slovenija_emso::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§101006500006").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`SlovenijaEmso` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use slovenija_emso::SlovenijaEmso;

fn record(id: &SlovenijaEmso) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: SlovenijaEmso = "0101006500006".parse().unwrap();
assert_eq!(id.as_str(), "0101006500006");
println!("{}", record(&id));
```

`SlovenijaEmso` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use slovenija_emso::compact;

assert_eq!(compact("0101006500006"), "0101006500006");
```

### 5. Check many values at once

```rust
use slovenija_emso::{is_valid, validate};

let inputs = ["0101006500006", "§101006500006", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["0101006500006"]);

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
| `0101006500006` | `Ok(())` |
| `0101006500007` | `Err(Error::Checksum)` |
| `3102006500006` | `Err(Error::Date)` |
| `010100650000` | `Err(Error::Length)` |
| `010100650000x` | `Err(Error::Characters)` |
| `2902000500004` | `Ok(())` |
| `0101006500030` | `Ok(())` |
| `0101006500090` | `Err(Error::Checksum)` |
| `2902900500004` | `Err(Error::Date)` |
| `§101006500006` | `Err(Error::Characters)` |

```rust
use slovenija_emso::{validate, Error};

assert_eq!(validate("0101006500006"), Ok(()));
assert_eq!(validate("0101006500007"), Err(Error::Checksum));
assert_eq!(validate("3102006500006"), Err(Error::Date));
assert_eq!(validate("010100650000"), Err(Error::Length));
assert_eq!(validate("010100650000x"), Err(Error::Characters));
assert_eq!(validate("2902000500004"), Ok(()));
assert_eq!(validate("0101006500030"), Ok(()));
assert_eq!(validate("0101006500090"), Err(Error::Checksum));
assert_eq!(validate("2902900500004"), Err(Error::Date));
assert_eq!(validate("§101006500006"), Err(Error::Characters));
```

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `Error::Length` | too few or too many characters once separators are removed | `010100650000` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `SlovenijaEmso` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
