# cesko-rodne-cislo

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
cesko-rodne-cislo = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use cesko_rodne_cislo::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("736028/5163"), Ok(()));
assert!(is_valid("736028/5163"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§36028/5163"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use cesko_rodne_cislo::validate;

let typed = "736028/5163";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use cesko_rodne_cislo::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§36028/5163").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`CeskoRodneCislo` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use cesko_rodne_cislo::CeskoRodneCislo;

fn record(id: &CeskoRodneCislo) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: CeskoRodneCislo = "736028/5163".parse().unwrap();
assert_eq!(id.as_str(), "7360285163");
println!("{}", record(&id));
```

`CeskoRodneCislo` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use cesko_rodne_cislo::compact;

assert_eq!(compact("736028/5163"), "7360285163");
```

### 5. Check many values at once

```rust
use cesko_rodne_cislo::{is_valid, validate};

let inputs = ["736028/5163", "§36028/5163", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["736028/5163"]);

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
| `736028/5163` | `Ok(())` |
| `710319/2745` | `Ok(())` |
| `535319/123` | `Ok(())` |
| `710319/2746` | `Err(Error::Checksum)` |
| `711319/2745` | `Err(Error::Date)` |
| `710319/123` | `Err(Error::Structure)` |
| `71031927` | `Err(Error::Length)` |
| `530101/123` | `Ok(())` |
| `540101/123` | `Err(Error::Structure)` |
| `047101/0012` | `Ok(())` |
| `800101/0040` | `Ok(())` |
| `010229/0016` | `Err(Error::Date)` |
| `736028/5164` | `Err(Error::Checksum)` |
| `§36028/5163` | `Err(Error::Characters)` |

```rust
use cesko_rodne_cislo::{validate, Error};

assert_eq!(validate("736028/5163"), Ok(()));
assert_eq!(validate("710319/2745"), Ok(()));
assert_eq!(validate("535319/123"), Ok(()));
assert_eq!(validate("710319/2746"), Err(Error::Checksum));
assert_eq!(validate("711319/2745"), Err(Error::Date));
assert_eq!(validate("710319/123"), Err(Error::Structure));
assert_eq!(validate("71031927"), Err(Error::Length));
assert_eq!(validate("530101/123"), Ok(()));
assert_eq!(validate("540101/123"), Err(Error::Structure));
assert_eq!(validate("047101/0012"), Ok(()));
assert_eq!(validate("800101/0040"), Ok(()));
assert_eq!(validate("010229/0016"), Err(Error::Date));
assert_eq!(validate("736028/5164"), Err(Error::Checksum));
assert_eq!(validate("§36028/5163"), Err(Error::Characters));
```

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `Error::Length` | too few or too many characters once separators are removed | `71031927` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `CeskoRodneCislo` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
