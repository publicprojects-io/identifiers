# australia-individual-healthcare-identifier

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
australia-individual-healthcare-identifier = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use australia_individual_healthcare_identifier::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("8003 6087 6543 2109"), Ok(()));
assert!(is_valid("8003 6087 6543 2109"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§003 6087 6543 2109"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use australia_individual_healthcare_identifier::validate;

let typed = "8003 6087 6543 2109";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use australia_individual_healthcare_identifier::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§003 6087 6543 2109").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`AustraliaIndividualHealthcareIdentifier` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use australia_individual_healthcare_identifier::AustraliaIndividualHealthcareIdentifier;

fn record(id: &AustraliaIndividualHealthcareIdentifier) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: AustraliaIndividualHealthcareIdentifier = "8003 6087 6543 2109".parse().unwrap();
assert_eq!(id.as_str(), "8003608765432109");
println!("{}", record(&id));
```

`AustraliaIndividualHealthcareIdentifier` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use australia_individual_healthcare_identifier::compact;

assert_eq!(compact("8003 6087 6543 2109"), "8003608765432109");
```

### 5. Check many values at once

```rust
use australia_individual_healthcare_identifier::{is_valid, validate};

let inputs = ["8003 6087 6543 2109", "§003 6087 6543 2109", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["8003 6087 6543 2109"]);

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
| `8003 6087 6543 2109` | `Ok(())` |
| `800360876543210` | `Err(Error::Length)` |
| `0003608765432109` | `Err(Error::Structure)` |
| `8003600765432109` | `Err(Error::Checksum)` |
| `§003 6087 6543 2109` | `Err(Error::Characters)` |

```rust
use australia_individual_healthcare_identifier::{validate, Error};

assert_eq!(validate("8003 6087 6543 2109"), Ok(()));
assert_eq!(validate("800360876543210"), Err(Error::Length));
assert_eq!(validate("0003608765432109"), Err(Error::Structure));
assert_eq!(validate("8003600765432109"), Err(Error::Checksum));
assert_eq!(validate("§003 6087 6543 2109"), Err(Error::Characters));
```

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Validation rules

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§003 6087 6543 2109` |
| `Error::Length` | too few or too many characters once separators are removed | `800360876543210` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0003608765432109` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8003600765432109` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `AustraliaIndividualHealthcareIdentifier` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- [Specification](spec/index.md)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
