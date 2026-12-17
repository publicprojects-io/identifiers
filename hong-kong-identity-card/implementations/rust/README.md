# hong-kong-identity-card

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
hong-kong-identity-card = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use hong_kong_identity_card::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("A123456(3)"), Ok(()));
assert!(is_valid("A123456(3)"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§123456(3)"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.

```rust
use hong_kong_identity_card::validate;

let typed = "A123456(3)";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use hong_kong_identity_card::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§123456(3)").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`HongKongIdentityCard` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use hong_kong_identity_card::HongKongIdentityCard;

fn record(id: &HongKongIdentityCard) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: HongKongIdentityCard = "A123456(3)".parse().unwrap();
assert_eq!(id.as_str(), "A1234563");
println!("{}", record(&id));
```

`HongKongIdentityCard` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.

```rust
use hong_kong_identity_card::compact;

assert_eq!(compact("A123456(3)"), "A1234563");
```

### 5. Check many values at once

```rust
use hong_kong_identity_card::{is_valid, validate};

let inputs = ["A123456(3)", "§123456(3)", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["A123456(3)"]);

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
| `A123456(3)` | `Ok(())` |
| `A1234563` | `Ok(())` |
| `A123456(4)` | `Err(Error::Checksum)` |
| `123456AB(3)` | `Err(Error::Structure)` |
| `A12345(3)` | `Err(Error::Length)` |
| `a123456(3)` | `Err(Error::Characters)` |
| `AB123402(A)` | `Ok(())` |
| `A123404(0)` | `Ok(())` |
| `ABC12345(6)` | `Err(Error::Structure)` |
| `A123456(B)` | `Err(Error::Structure)` |
| `§123456(3)` | `Err(Error::Characters)` |

```rust
use hong_kong_identity_card::{validate, Error};

assert_eq!(validate("A123456(3)"), Ok(()));
assert_eq!(validate("A1234563"), Ok(()));
assert_eq!(validate("A123456(4)"), Err(Error::Checksum));
assert_eq!(validate("123456AB(3)"), Err(Error::Structure));
assert_eq!(validate("A12345(3)"), Err(Error::Length));
assert_eq!(validate("a123456(3)"), Err(Error::Characters));
assert_eq!(validate("AB123402(A)"), Ok(()));
assert_eq!(validate("A123404(0)"), Ok(()));
assert_eq!(validate("ABC12345(6)"), Err(Error::Structure));
assert_eq!(validate("A123456(B)"), Err(Error::Structure));
assert_eq!(validate("§123456(3)"), Err(Error::Characters));
```

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `Error::Length` | too few or too many characters once separators are removed | `A12345(3)` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `HongKongIdentityCard` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
