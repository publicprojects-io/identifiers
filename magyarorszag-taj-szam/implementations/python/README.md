# magyarorszag-taj-szam-with-python

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-magyarorszag-taj-szam
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_magyarorszag_taj_szam`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_magyarorszag_taj_szam import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("111 111 110")  # None
is_valid("111 111 110")  # True

# A malformed value fails with the rule it broke.
validate("§11 111 110") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_magyarorszag_taj_szam import is_valid, validate

typed = "111 111 110"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_magyarorszag_taj_szam import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§11 111 110")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_magyarorszag_taj_szam import MagyarorszagTajSzam

number = MagyarorszagTajSzam.parse("111 111 110")
assert number.value == "111111110"
assert str(number) == "111111110"
assert f"stored {len(number.value)} characters" == "stored 9 characters"
```

### 4. Normalize before storing

```python
from publicprojects_magyarorszag_taj_szam import compact

assert compact("111 111 110") == "111111110"
```

### 5. Check many values at once

```python
from publicprojects_magyarorszag_taj_szam import is_valid, validate

inputs = ["111 111 110", "§11 111 110", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["111 111 110"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_magyarorszag_taj_szam import ErrorKind, IdentifierError, MagyarorszagTajSzam

try:
    MagyarorszagTajSzam.parse("§11 111 110")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert MagyarorszagTajSzam.try_parse("§11 111 110") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111 111 110` | `None` |
| `123 456 788` | `None` |
| `123 456 789` | `ErrorKind.CHECKSUM` |
| `123 456 78` | `ErrorKind.LENGTH` |
| `123 456 78x` | `ErrorKind.CHARACTERS` |
| `111 111 111` | `ErrorKind.CHECKSUM` |
| `§11 111 110` | `ErrorKind.CHARACTERS` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123 456 78` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `MagyarorszagTajSzam` | A validated, immutable value: `MagyarorszagTajSzam(value)` or `MagyarorszagTajSzam.parse(value)` (raise `IdentifierError`), `MagyarorszagTajSzam.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_magyarorszag_taj_szam)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
