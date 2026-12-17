# nederland-paspoort-nummer

Validate the **National Passport Number** of **Netherlands** — Paspoortnummer (Nederland) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

**Where to find it:** Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
nederland-paspoort-nummer = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use nederland_paspoort_nummer::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("SPECI2014"), Ok(()));
assert!(is_valid("SPECI2014"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§PECI2014"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use nederland_paspoort_nummer::validate;

let typed = "SPECI2014";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use nederland_paspoort_nummer::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§PECI2014").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`NederlandPaspoortNummer` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use nederland_paspoort_nummer::NederlandPaspoortNummer;

fn record(id: &NederlandPaspoortNummer) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: NederlandPaspoortNummer = "SPECI2014".parse().unwrap();
assert_eq!(id.as_str(), "SPECI2014");
println!("{}", record(&id));
```

`NederlandPaspoortNummer` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use nederland_paspoort_nummer::compact;

assert_eq!(compact("SPECI2014"), "SPECI2014");
```

### 5. Check many values at once

```rust
use nederland_paspoort_nummer::{is_valid, validate};

let inputs = ["SPECI2014", "§PECI2014", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["SPECI2014"]);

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
| `SPECI2014` | `Ok(())` |
| `SPOCI2014` | `Err(Error::Structure)` |
| `S1ECI2014` | `Err(Error::Structure)` |
| `SPECI201X` | `Err(Error::Structure)` |
| `SPECI201` | `Err(Error::Length)` |
| `§PECI2014` | `Err(Error::Characters)` |

```rust
use nederland_paspoort_nummer::{validate, Error};

assert_eq!(validate("SPECI2014"), Ok(()));
assert_eq!(validate("SPOCI2014"), Err(Error::Structure));
assert_eq!(validate("S1ECI2014"), Err(Error::Structure));
assert_eq!(validate("SPECI201X"), Err(Error::Structure));
assert_eq!(validate("SPECI201"), Err(Error::Length));
assert_eq!(validate("§PECI2014"), Err(Error::Characters));
```

## Format

9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

## Validation rules

Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§PECI2014` |
| `Error::Length` | too few or too many characters once separators are removed | `SPECI201` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `SPOCI2014` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `NederlandPaspoortNummer` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- [Specification](spec/index.md)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
