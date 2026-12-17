# luxembourg-matricule-with-python

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-luxembourg-matricule
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_luxembourg_matricule`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_luxembourg_matricule import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1893 1201 05732")  # None
is_valid("1893 1201 05732")  # True

# A malformed value fails with the rule it broke.
validate("§893 1201 05732") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_luxembourg_matricule import is_valid, validate

typed = "1893 1201 05732"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_luxembourg_matricule import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§893 1201 05732")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_luxembourg_matricule import LuxembourgMatricule

number = LuxembourgMatricule.parse("1893 1201 05732")
assert number.value == "1893120105732"
assert str(number) == "1893120105732"
assert f"stored {len(number.value)} characters" == "stored 13 characters"
```

### 4. Normalize before storing

```python
from publicprojects_luxembourg_matricule import compact

assert compact("1893 1201 05732") == "1893120105732"
```

### 5. Check many values at once

```python
from publicprojects_luxembourg_matricule import is_valid, validate

inputs = ["1893 1201 05732", "§893 1201 05732", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1893 1201 05732"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_luxembourg_matricule import ErrorKind, IdentifierError, LuxembourgMatricule

try:
    LuxembourgMatricule.parse("§893 1201 05732")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert LuxembourgMatricule.try_parse("§893 1201 05732") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `None` |
| `1893120105742` | `ErrorKind.CHECKSUM` |
| `1893120105733` | `ErrorKind.CHECKSUM` |
| `1893130105732` | `ErrorKind.DATE` |
| `189312010573` | `ErrorKind.LENGTH` |
| `§893 1201 05732` | `ErrorKind.CHARACTERS` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `189312010573` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `LuxembourgMatricule` | A validated, immutable value: `LuxembourgMatricule(value)` or `LuxembourgMatricule.parse(value)` (raise `IdentifierError`), `LuxembourgMatricule.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_luxembourg_matricule)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
