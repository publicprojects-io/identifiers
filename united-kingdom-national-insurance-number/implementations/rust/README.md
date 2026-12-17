# united-kingdom-national-insurance-number

Validate the **National Insurance Number (NINO)** of **United Kingdom** in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
united-kingdom-national-insurance-number = "0.1.1"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use united_kingdom_national_insurance_number::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("AB 12 34 56 C"), Ok(()));
assert!(is_valid("AB 12 34 56 C"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§B 12 34 56 C"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use united_kingdom_national_insurance_number::validate;

let typed = "AB 12 34 56 C";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use united_kingdom_national_insurance_number::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§B 12 34 56 C").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`UnitedKingdomNationalInsuranceNumber` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use united_kingdom_national_insurance_number::UnitedKingdomNationalInsuranceNumber;

fn record(id: &UnitedKingdomNationalInsuranceNumber) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: UnitedKingdomNationalInsuranceNumber = "AB 12 34 56 C".parse().unwrap();
assert_eq!(id.as_str(), "AB123456C");
println!("{}", record(&id));
```

`UnitedKingdomNationalInsuranceNumber` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use united_kingdom_national_insurance_number::compact;

assert_eq!(compact("AB 12 34 56 C"), "AB123456C");
```

### 5. Check many values at once

```rust
use united_kingdom_national_insurance_number::{is_valid, validate};

let inputs = ["AB 12 34 56 C", "§B 12 34 56 C", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["AB 12 34 56 C"]);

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
| `AB 12 34 56 C` | `Ok(())` |
| `JG103759A` | `Ok(())` |
| `DA123456C` | `Err(Error::Structure)` |
| `AO123456C` | `Err(Error::Structure)` |
| `BG123456C` | `Err(Error::Structure)` |
| `ZZ123456C` | `Err(Error::Structure)` |
| `AB123456E` | `Err(Error::Structure)` |
| `AB12345C` | `Err(Error::Length)` |
| `AB123456A` | `Ok(())` |
| `§B 12 34 56 C` | `Err(Error::Characters)` |

```rust
use united_kingdom_national_insurance_number::{validate, Error};

assert_eq!(validate("AB 12 34 56 C"), Ok(()));
assert_eq!(validate("JG103759A"), Ok(()));
assert_eq!(validate("DA123456C"), Err(Error::Structure));
assert_eq!(validate("AO123456C"), Err(Error::Structure));
assert_eq!(validate("BG123456C"), Err(Error::Structure));
assert_eq!(validate("ZZ123456C"), Err(Error::Structure));
assert_eq!(validate("AB123456E"), Err(Error::Structure));
assert_eq!(validate("AB12345C"), Err(Error::Length));
assert_eq!(validate("AB123456A"), Ok(()));
assert_eq!(validate("§B 12 34 56 C"), Err(Error::Characters));
```

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `Error::Length` | too few or too many characters once separators are removed | `AB12345C` |
| `Error::Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
