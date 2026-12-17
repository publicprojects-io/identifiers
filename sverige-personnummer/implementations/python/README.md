# sverige-personnummer-with-python

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-sverige-personnummer
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_sverige_personnummer`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_sverige_personnummer import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("811218-9876")  # None
is_valid("811218-9876")  # True

# A malformed value fails with the rule it broke.
validate("§11218-9876") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_sverige_personnummer import is_valid, validate

typed = "811218-9876"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_sverige_personnummer import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§11218-9876")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_sverige_personnummer import SverigePersonnummer

number = SverigePersonnummer.parse("811218-9876")
assert number.value == "8112189876"
assert str(number) == "8112189876"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_sverige_personnummer import compact

assert compact("811218-9876") == "8112189876"
```

### 5. Check many values at once

```python
from publicprojects_sverige_personnummer import is_valid, validate

inputs = ["811218-9876", "§11218-9876", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["811218-9876"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_sverige_personnummer import ErrorKind, IdentifierError, SverigePersonnummer

try:
    SverigePersonnummer.parse("§11218-9876")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert SverigePersonnummer.try_parse("§11218-9876") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `811218-9876` | `None` |
| `811228-9874` | `None` |
| `19811228-9874` | `None` |
| `198112289874` | `None` |
| `198102909874` | `ErrorKind.DATE` |
| `811228-9875` | `ErrorKind.CHECKSUM` |
| `19810230-9874` | `ErrorKind.DATE` |
| `811228-987` | `ErrorKind.LENGTH` |
| `81122x-9874` | `ErrorKind.CHARACTERS` |
| `811218+9876` | `None` |
| `811278-9873` | `None` |
| `20000229-2399` | `None` |
| `19000229-2399` | `ErrorKind.DATE` |
| `19811218-9877` | `ErrorKind.CHECKSUM` |
| `§11218-9876` | `ErrorKind.CHARACTERS` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `811228-987` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `198102909874` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated, immutable value: `SverigePersonnummer(value)` or `SverigePersonnummer.parse(value)` (raise `IdentifierError`), `SverigePersonnummer.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_sverige_personnummer)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
