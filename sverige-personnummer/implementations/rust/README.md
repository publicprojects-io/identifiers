# sverige-personnummer

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
sverige-personnummer = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use sverige_personnummer::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("811218-9876"), Ok(()));
assert!(is_valid("811218-9876"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§11218-9876"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.

```rust
use sverige_personnummer::validate;

let typed = "811218-9876";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use sverige_personnummer::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§11218-9876").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`SverigePersonnummer` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use sverige_personnummer::SverigePersonnummer;

fn record(id: &SverigePersonnummer) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: SverigePersonnummer = "811218-9876".parse().unwrap();
assert_eq!(id.as_str(), "8112189876");
println!("{}", record(&id));
```

`SverigePersonnummer` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.

```rust
use sverige_personnummer::compact;

assert_eq!(compact("811218-9876"), "8112189876");
```

### 5. Check many values at once

```rust
use sverige_personnummer::{is_valid, validate};

let inputs = ["811218-9876", "§11218-9876", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["811218-9876"]);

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
| `811218-9876` | `Ok(())` |
| `811228-9874` | `Ok(())` |
| `19811228-9874` | `Ok(())` |
| `198112289874` | `Ok(())` |
| `198102909874` | `Err(Error::Date)` |
| `811228-9875` | `Err(Error::Checksum)` |
| `19810230-9874` | `Err(Error::Date)` |
| `811228-987` | `Err(Error::Length)` |
| `81122x-9874` | `Err(Error::Characters)` |
| `811218+9876` | `Ok(())` |
| `811278-9873` | `Ok(())` |
| `20000229-2399` | `Ok(())` |
| `19000229-2399` | `Err(Error::Date)` |
| `19811218-9877` | `Err(Error::Checksum)` |
| `§11218-9876` | `Err(Error::Characters)` |

```rust
use sverige_personnummer::{validate, Error};

assert_eq!(validate("811218-9876"), Ok(()));
assert_eq!(validate("811228-9874"), Ok(()));
assert_eq!(validate("19811228-9874"), Ok(()));
assert_eq!(validate("198112289874"), Ok(()));
assert_eq!(validate("198102909874"), Err(Error::Date));
assert_eq!(validate("811228-9875"), Err(Error::Checksum));
assert_eq!(validate("19810230-9874"), Err(Error::Date));
assert_eq!(validate("811228-987"), Err(Error::Length));
assert_eq!(validate("81122x-9874"), Err(Error::Characters));
assert_eq!(validate("811218+9876"), Ok(()));
assert_eq!(validate("811278-9873"), Ok(()));
assert_eq!(validate("20000229-2399"), Ok(()));
assert_eq!(validate("19000229-2399"), Err(Error::Date));
assert_eq!(validate("19811218-9877"), Err(Error::Checksum));
assert_eq!(validate("§11218-9876"), Err(Error::Characters));
```

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `Error::Length` | too few or too many characters once separators are removed | `811228-987` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `198102909874` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
