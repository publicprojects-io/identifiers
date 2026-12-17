# iran-kod-e-melli-with-python

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-iran-kod-e-melli
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_iran_kod_e_melli`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_iran_kod_e_melli import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("0499370899")  # None
is_valid("0499370899")  # True

# A malformed value fails with the rule it broke.
validate("§499370899") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_iran_kod_e_melli import is_valid, validate

typed = "0499370899"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_iran_kod_e_melli import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§499370899")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_iran_kod_e_melli import IranKodEMelli

number = IranKodEMelli.parse("0499370899")
assert number.value == "0499370899"
assert str(number) == "0499370899"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_iran_kod_e_melli import compact

assert compact("0499370899") == "0499370899"
```

### 5. Check many values at once

```python
from publicprojects_iran_kod_e_melli import is_valid, validate

inputs = ["0499370899", "§499370899", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["0499370899"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_iran_kod_e_melli import ErrorKind, IdentifierError, IranKodEMelli

try:
    IranKodEMelli.parse("§499370899")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert IranKodEMelli.try_parse("§499370899") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0499370899` | `None` |
| `0499370898` | `ErrorKind.CHECKSUM` |
| `1111111111` | `ErrorKind.STRUCTURE` |
| `049937089` | `ErrorKind.LENGTH` |
| `049937089x` | `ErrorKind.CHARACTERS` |
| `0499370090` | `None` |
| `0499370041` | `None` |
| `0499370890` | `ErrorKind.CHECKSUM` |
| `§499370899` | `ErrorKind.CHARACTERS` |

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Validation rules

Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `049937089x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `049937089` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1111111111` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0499370898` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `IranKodEMelli` | A validated, immutable value: `IranKodEMelli(value)` or `IranKodEMelli.parse(value)` (raise `IdentifierError`), `IranKodEMelli.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_iran_kod_e_melli)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `iran-kod-e-melli` for every input.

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
