# osterreich-sozialversicherungsnummer-with-python

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-osterreich-sozialversicherungsnummer
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_osterreich_sozialversicherungsnummer`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_osterreich_sozialversicherungsnummer import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1237 010180")  # None
is_valid("1237 010180")  # True

# A malformed value fails with the rule it broke.
validate("§237 010180") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_osterreich_sozialversicherungsnummer import is_valid, validate

typed = "1237 010180"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_osterreich_sozialversicherungsnummer import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§237 010180")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_osterreich_sozialversicherungsnummer import OsterreichSozialversicherungsnummer

number = OsterreichSozialversicherungsnummer.parse("1237 010180")
assert number.value == "1237010180"
assert str(number) == "1237010180"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_osterreich_sozialversicherungsnummer import compact

assert compact("1237 010180") == "1237010180"
```

### 5. Check many values at once

```python
from publicprojects_osterreich_sozialversicherungsnummer import is_valid, validate

inputs = ["1237 010180", "§237 010180", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1237 010180"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_osterreich_sozialversicherungsnummer import (
    ErrorKind,
    IdentifierError,
    OsterreichSozialversicherungsnummer,
)

try:
    OsterreichSozialversicherungsnummer.parse("§237 010180")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert OsterreichSozialversicherungsnummer.try_parse("§237 010180") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `None` |
| `1238 010180` | `ErrorKind.CHECKSUM` |
| `1237 320180` | `ErrorKind.DATE` |
| `1237 01018` | `ErrorKind.LENGTH` |
| `0237010180` | `ErrorKind.STRUCTURE` |
| `§237 010180` | `ErrorKind.CHARACTERS` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1237 01018` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `OsterreichSozialversicherungsnummer` | A validated, immutable value: `OsterreichSozialversicherungsnummer(value)` or `OsterreichSozialversicherungsnummer.parse(value)` (raise `IdentifierError`), `OsterreichSozialversicherungsnummer.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_osterreich_sozialversicherungsnummer)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
