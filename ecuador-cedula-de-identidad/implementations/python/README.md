# ecuador-cedula-de-identidad-with-python

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-ecuador-cedula-de-identidad
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_ecuador_cedula_de_identidad`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_ecuador_cedula_de_identidad import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1710034065")  # None
is_valid("1710034065")  # True

# A malformed value fails with the rule it broke.
validate("§710034065") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_ecuador_cedula_de_identidad import is_valid, validate

typed = "1710034065"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_ecuador_cedula_de_identidad import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§710034065")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_ecuador_cedula_de_identidad import EcuadorCedulaDeIdentidad

number = EcuadorCedulaDeIdentidad.parse("1710034065")
assert number.value == "1710034065"
assert str(number) == "1710034065"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_ecuador_cedula_de_identidad import compact

assert compact("1710034065") == "1710034065"
```

### 5. Check many values at once

```python
from publicprojects_ecuador_cedula_de_identidad import is_valid, validate

inputs = ["1710034065", "§710034065", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1710034065"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_ecuador_cedula_de_identidad import (
    EcuadorCedulaDeIdentidad,
    ErrorKind,
    IdentifierError,
)

try:
    EcuadorCedulaDeIdentidad.parse("§710034065")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert EcuadorCedulaDeIdentidad.try_parse("§710034065") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `None` |
| `1710034066` | `ErrorKind.CHECKSUM` |
| `9910034065` | `ErrorKind.STRUCTURE` |
| `1760034065` | `ErrorKind.STRUCTURE` |
| `171003406` | `ErrorKind.LENGTH` |
| `171003406x` | `ErrorKind.CHARACTERS` |
| `3010034068` | `None` |
| `2510034065` | `ErrorKind.STRUCTURE` |
| `§710034065` | `ErrorKind.CHARACTERS` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `171003406` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `EcuadorCedulaDeIdentidad` | A validated, immutable value: `EcuadorCedulaDeIdentidad(value)` or `EcuadorCedulaDeIdentidad.parse(value)` (raise `IdentifierError`), `EcuadorCedulaDeIdentidad.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_ecuador_cedula_de_identidad)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
