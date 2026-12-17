# tuaisceart-eireann-health-and-care-number-with-python

Validate the **Health and Care (H&C) Number** of **Tuaisceart Eireann** — Health and Care (H&C) Number (Tuaisceart Eireann / Tuaisceart Éireann) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`tuaisceart-eireann-health-and-care-number`](https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

**Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-tuaisceart-eireann-health-and-care-number
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_tuaisceart_eireann_health_and_care_number`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("943 476 5919")  # None
is_valid("943 476 5919")  # True

# A malformed value fails with the rule it broke.
validate("§43 476 5919") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import is_valid, validate

typed = "943 476 5919"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§43 476 5919")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import (
    TuaisceartEireannHealthAndCareNumber,
)

number = TuaisceartEireannHealthAndCareNumber.parse("943 476 5919")
assert number.value == "9434765919"
assert str(number) == "9434765919"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import compact

assert compact("943 476 5919") == "9434765919"
```

### 5. Check many values at once

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import is_valid, validate

inputs = ["943 476 5919", "§43 476 5919", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["943 476 5919"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_tuaisceart_eireann_health_and_care_number import (
    ErrorKind,
    IdentifierError,
    TuaisceartEireannHealthAndCareNumber,
)

try:
    TuaisceartEireannHealthAndCareNumber.parse("§43 476 5919")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert TuaisceartEireannHealthAndCareNumber.try_parse("§43 476 5919") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `None` |
| `9434765919` | `None` |
| `943 476 5900` | `None` |
| `999 999 9999` | `None` |
| `943 476 5918` | `ErrorKind.CHECKSUM` |
| `943 476 5960` | `ErrorKind.CHECKSUM` |
| `943 476 591` | `ErrorKind.LENGTH` |
| `943 476 59190` | `ErrorKind.LENGTH` |
| `943 476 591X` | `ErrorKind.CHARACTERS` |
| (empty string) | `ErrorKind.CHARACTERS` |
| `9434765080` | `None` |
| `9434765030` | `ErrorKind.CHECKSUM` |
| `9434765918` | `ErrorKind.CHECKSUM` |
| `§43 476 5919` | `ErrorKind.CHARACTERS` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `943 476 591` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `TuaisceartEireannHealthAndCareNumber` | A validated, immutable value: `TuaisceartEireannHealthAndCareNumber(value)` or `TuaisceartEireannHealthAndCareNumber.parse(value)` (raise `IdentifierError`), `TuaisceartEireannHealthAndCareNumber.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_tuaisceart_eireann_health_and_care_number)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `tuaisceart-eireann-health-and-care-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- [Specification](spec/index.md)
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
