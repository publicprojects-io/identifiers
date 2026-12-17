# united-states-social-security-number

Validate the **Social Security Number (SSN)** of **United States** in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
united-states-social-security-number = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use united_states_social_security_number::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("123-45-6789"), Ok(()));
assert!(is_valid("123-45-6789"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§23-45-6789"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use united_states_social_security_number::validate;

let typed = "123-45-6789";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use united_states_social_security_number::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§23-45-6789").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`UnitedStatesSocialSecurityNumber` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use united_states_social_security_number::UnitedStatesSocialSecurityNumber;

fn record(id: &UnitedStatesSocialSecurityNumber) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: UnitedStatesSocialSecurityNumber = "123-45-6789".parse().unwrap();
assert_eq!(id.as_str(), "123456789");
println!("{}", record(&id));
```

`UnitedStatesSocialSecurityNumber` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use united_states_social_security_number::compact;

assert_eq!(compact("123-45-6789"), "123456789");
```

### 5. Check many values at once

```rust
use united_states_social_security_number::{is_valid, validate};

let inputs = ["123-45-6789", "§23-45-6789", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["123-45-6789"]);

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
| `123-45-6789` | `Ok(())` |
| `899-99-9999` | `Ok(())` |
| `000-12-3456` | `Err(Error::Structure)` |
| `666-12-3456` | `Err(Error::Structure)` |
| `900-12-3456` | `Err(Error::Structure)` |
| `123-00-6789` | `Err(Error::Structure)` |
| `123-45-0000` | `Err(Error::Structure)` |
| `123-45-678` | `Err(Error::Length)` |
| `123-45-678x` | `Err(Error::Characters)` |
| `000-45-6789` | `Err(Error::Structure)` |
| `666-45-6789` | `Err(Error::Structure)` |
| `900-45-6789` | `Err(Error::Structure)` |
| `§23-45-6789` | `Err(Error::Characters)` |

```rust
use united_states_social_security_number::{validate, Error};

assert_eq!(validate("123-45-6789"), Ok(()));
assert_eq!(validate("899-99-9999"), Ok(()));
assert_eq!(validate("000-12-3456"), Err(Error::Structure));
assert_eq!(validate("666-12-3456"), Err(Error::Structure));
assert_eq!(validate("900-12-3456"), Err(Error::Structure));
assert_eq!(validate("123-00-6789"), Err(Error::Structure));
assert_eq!(validate("123-45-0000"), Err(Error::Structure));
assert_eq!(validate("123-45-678"), Err(Error::Length));
assert_eq!(validate("123-45-678x"), Err(Error::Characters));
assert_eq!(validate("000-45-6789"), Err(Error::Structure));
assert_eq!(validate("666-45-6789"), Err(Error::Structure));
assert_eq!(validate("900-45-6789"), Err(Error::Structure));
assert_eq!(validate("§23-45-6789"), Err(Error::Characters));
```

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `Error::Length` | too few or too many characters once separators are removed | `123-45-678` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
