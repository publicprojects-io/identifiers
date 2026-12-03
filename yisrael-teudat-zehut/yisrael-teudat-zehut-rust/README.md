# yisrael-teudat-zehut

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
yisrael-teudat-zehut = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use yisrael_teudat_zehut::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("000000018"), Ok(()));
assert!(is_valid("000000018"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§00000018"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use yisrael_teudat_zehut::validate;

let typed = "000000018";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use yisrael_teudat_zehut::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§00000018").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`YisraelTeudatZehut` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use yisrael_teudat_zehut::YisraelTeudatZehut;

fn record(id: &YisraelTeudatZehut) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: YisraelTeudatZehut = "000000018".parse().unwrap();
assert_eq!(id.as_str(), "000000018");
println!("{}", record(&id));
```

`YisraelTeudatZehut` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use yisrael_teudat_zehut::compact;

assert_eq!(compact("000000018"), "000000018");
```

### 5. Check many values at once

```rust
use yisrael_teudat_zehut::{is_valid, validate};

let inputs = ["000000018", "§00000018", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["000000018"]);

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
| `000000018` | `Ok(())` |
| `123456782` | `Ok(())` |
| `123456783` | `Err(Error::Checksum)` |
| `18` | `Err(Error::Length)` |
| `12345678x` | `Err(Error::Characters)` |
| `000000019` | `Err(Error::Checksum)` |
| `§00000018` | `Err(Error::Characters)` |

```rust
use yisrael_teudat_zehut::{validate, Error};

assert_eq!(validate("000000018"), Ok(()));
assert_eq!(validate("123456782"), Ok(()));
assert_eq!(validate("123456783"), Err(Error::Checksum));
assert_eq!(validate("18"), Err(Error::Length));
assert_eq!(validate("12345678x"), Err(Error::Characters));
assert_eq!(validate("000000019"), Err(Error::Checksum));
assert_eq!(validate("§00000018"), Err(Error::Characters));
```

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `Error::Length` | too few or too many characters once separators are removed | `18` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
