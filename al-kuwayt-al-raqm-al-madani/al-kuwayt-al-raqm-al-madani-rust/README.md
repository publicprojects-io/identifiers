# al-kuwayt-al-raqm-al-madani

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
al-kuwayt-al-raqm-al-madani = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use al_kuwayt_al_raqm_al_madani::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("290011501239"), Ok(()));
assert!(is_valid("290011501239"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§90011501239"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use al_kuwayt_al_raqm_al_madani::validate;

let typed = "290011501239";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use al_kuwayt_al_raqm_al_madani::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§90011501239").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`AlKuwaytAlRaqmAlMadani` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use al_kuwayt_al_raqm_al_madani::AlKuwaytAlRaqmAlMadani;

fn record(id: &AlKuwaytAlRaqmAlMadani) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: AlKuwaytAlRaqmAlMadani = "290011501239".parse().unwrap();
assert_eq!(id.as_str(), "290011501239");
println!("{}", record(&id));
```

`AlKuwaytAlRaqmAlMadani` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use al_kuwayt_al_raqm_al_madani::compact;

assert_eq!(compact("290011501239"), "290011501239");
```

### 5. Check many values at once

```rust
use al_kuwayt_al_raqm_al_madani::{is_valid, validate};

let inputs = ["290011501239", "§90011501239", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["290011501239"]);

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
| `290011501239` | `Ok(())` |
| `29001150123` | `Err(Error::Length)` |
| `190011501239` | `Err(Error::Structure)` |
| `290013501239` | `Err(Error::Date)` |
| `290011501238` | `Err(Error::Checksum)` |
| `290011501247` | `Ok(())` |
| `000000000027` | `Err(Error::Structure)` |
| `§90011501239` | `Err(Error::Characters)` |

```rust
use al_kuwayt_al_raqm_al_madani::{validate, Error};

assert_eq!(validate("290011501239"), Ok(()));
assert_eq!(validate("29001150123"), Err(Error::Length));
assert_eq!(validate("190011501239"), Err(Error::Structure));
assert_eq!(validate("290013501239"), Err(Error::Date));
assert_eq!(validate("290011501238"), Err(Error::Checksum));
assert_eq!(validate("290011501247"), Ok(()));
assert_eq!(validate("000000000027"), Err(Error::Structure));
assert_eq!(validate("§90011501239"), Err(Error::Characters));
```

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `Error::Length` | too few or too many characters once separators are removed | `29001150123` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `290013501239` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
