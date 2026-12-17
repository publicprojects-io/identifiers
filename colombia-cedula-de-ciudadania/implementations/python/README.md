# colombia-cedula-de-ciudadania-with-python

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`colombia-cedula-de-ciudadania`](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania/tree/main/implementations/rust): same rules, same results.

## Introduction

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-colombia-cedula-de-ciudadania
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_colombia_cedula_de_ciudadania`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_colombia_cedula_de_ciudadania import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1.020.304.050")  # None
is_valid("1.020.304.050")  # True

# A malformed value fails with the rule it broke.
validate("§.020.304.050") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_colombia_cedula_de_ciudadania import is_valid, validate

typed = "1.020.304.050"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_colombia_cedula_de_ciudadania import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§.020.304.050")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_colombia_cedula_de_ciudadania import ColombiaCedulaDeCiudadania

number = ColombiaCedulaDeCiudadania.parse("1.020.304.050")
assert number.value == "1020304050"
assert str(number) == "1020304050"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_colombia_cedula_de_ciudadania import compact

assert compact("1.020.304.050") == "1020304050"
```

### 5. Check many values at once

```python
from publicprojects_colombia_cedula_de_ciudadania import is_valid, validate

inputs = ["1.020.304.050", "§.020.304.050", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1.020.304.050"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_colombia_cedula_de_ciudadania import (
    ColombiaCedulaDeCiudadania,
    ErrorKind,
    IdentifierError,
)

try:
    ColombiaCedulaDeCiudadania.parse("§.020.304.050")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert ColombiaCedulaDeCiudadania.try_parse("§.020.304.050") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1.020.304.050` | `None` |
| `10203040500` | `ErrorKind.LENGTH` |
| `§.020.304.050` | `ErrorKind.CHARACTERS` |

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Validation rules

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§.020.304.050` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `10203040500` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `ColombiaCedulaDeCiudadania` | A validated, immutable value: `ColombiaCedulaDeCiudadania(value)` or `ColombiaCedulaDeCiudadania.parse(value)` (raise `IdentifierError`), `ColombiaCedulaDeCiudadania.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_colombia_cedula_de_ciudadania)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `colombia-cedula-de-ciudadania` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
