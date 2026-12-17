# peru-documento-nacional-de-identidad-with-python

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-peru-documento-nacional-de-identidad
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_peru_documento_nacional_de_identidad`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_peru_documento_nacional_de_identidad import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("10117410-2")  # None
is_valid("10117410-2")  # True

# A malformed value fails with the rule it broke.
validate("§0117410-2") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_peru_documento_nacional_de_identidad import is_valid, validate

typed = "10117410-2"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_peru_documento_nacional_de_identidad import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§0117410-2")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_peru_documento_nacional_de_identidad import PeruDocumentoNacionalDeIdentidad

number = PeruDocumentoNacionalDeIdentidad.parse("10117410-2")
assert number.value == "101174102"
assert str(number) == "101174102"
assert f"stored {len(number.value)} characters" == "stored 9 characters"
```

### 4. Normalize before storing

```python
from publicprojects_peru_documento_nacional_de_identidad import compact

assert compact("10117410-2") == "101174102"
```

### 5. Check many values at once

```python
from publicprojects_peru_documento_nacional_de_identidad import is_valid, validate

inputs = ["10117410-2", "§0117410-2", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["10117410-2"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_peru_documento_nacional_de_identidad import (
    ErrorKind,
    IdentifierError,
    PeruDocumentoNacionalDeIdentidad,
)

try:
    PeruDocumentoNacionalDeIdentidad.parse("§0117410-2")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert PeruDocumentoNacionalDeIdentidad.try_parse("§0117410-2") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `None` |
| `10117410` | `None` |
| `10117410-G` | `None` |
| `10117410-3` | `ErrorKind.CHECKSUM` |
| `1011741020` | `ErrorKind.LENGTH` |
| `§0117410-2` | `ErrorKind.CHARACTERS` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1011741020` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `PeruDocumentoNacionalDeIdentidad` | A validated, immutable value: `PeruDocumentoNacionalDeIdentidad(value)` or `PeruDocumentoNacionalDeIdentidad.parse(value)` (raise `IdentifierError`), `PeruDocumentoNacionalDeIdentidad.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_peru_documento_nacional_de_identidad)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
