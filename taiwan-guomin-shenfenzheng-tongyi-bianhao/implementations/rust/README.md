# taiwan-guomin-shenfenzheng-tongyi-bianhao

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
taiwan-guomin-shenfenzheng-tongyi-bianhao = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("A123456789"), Ok(()));
assert!(is_valid("A123456789"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§123456789"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::validate;

let typed = "A123456789";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§123456789").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`TaiwanGuominShenfenzhengTongyiBianhao` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::TaiwanGuominShenfenzhengTongyiBianhao;

fn record(id: &TaiwanGuominShenfenzhengTongyiBianhao) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: TaiwanGuominShenfenzhengTongyiBianhao = "A123456789".parse().unwrap();
assert_eq!(id.as_str(), "A123456789");
println!("{}", record(&id));
```

`TaiwanGuominShenfenzhengTongyiBianhao` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::compact;

assert_eq!(compact("A123456789"), "A123456789");
```

### 5. Check many values at once

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::{is_valid, validate};

let inputs = ["A123456789", "§123456789", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["A123456789"]);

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
| `A123456789` | `Ok(())` |
| `A12345678` | `Err(Error::Length)` |
| `0123456789` | `Err(Error::Structure)` |
| `B123456789` | `Err(Error::Checksum)` |
| `§123456789` | `Err(Error::Characters)` |

```rust
use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};

assert_eq!(validate("A123456789"), Ok(()));
assert_eq!(validate("A12345678"), Err(Error::Length));
assert_eq!(validate("0123456789"), Err(Error::Structure));
assert_eq!(validate("B123456789"), Err(Error::Checksum));
assert_eq!(validate("§123456789"), Err(Error::Characters));
```

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `Error::Length` | too few or too many characters once separators are removed | `A12345678` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `TaiwanGuominShenfenzhengTongyiBianhao` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
