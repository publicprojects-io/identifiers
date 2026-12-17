# belgique-numero-de-registre-national-with-python

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-belgique-numero-de-registre-national
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_belgique_numero_de_registre_national`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_belgique_numero_de_registre_national import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("85.07.30-033.28")  # None
is_valid("85.07.30-033.28")  # True

# A malformed value fails with the rule it broke.
validate("§5.07.30-033.28") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_belgique_numero_de_registre_national import is_valid, validate

typed = "85.07.30-033.28"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_belgique_numero_de_registre_national import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§5.07.30-033.28")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_belgique_numero_de_registre_national import BelgiqueNumeroDeRegistreNational

number = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
assert number.value == "85073003328"
assert str(number) == "85073003328"
assert f"stored {len(number.value)} characters" == "stored 11 characters"
```

### 4. Normalize before storing

```python
from publicprojects_belgique_numero_de_registre_national import compact

assert compact("85.07.30-033.28") == "85073003328"
```

### 5. Check many values at once

```python
from publicprojects_belgique_numero_de_registre_national import is_valid, validate

inputs = ["85.07.30-033.28", "§5.07.30-033.28", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["85.07.30-033.28"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_belgique_numero_de_registre_national import (
    BelgiqueNumeroDeRegistreNational,
    ErrorKind,
    IdentifierError,
)

try:
    BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert BelgiqueNumeroDeRegistreNational.try_parse("§5.07.30-033.28") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `None` |
| `85.07.30-033.29` | `ErrorKind.CHECKSUM` |
| `85.19.30-033.28` | `ErrorKind.DATE` |
| `85.07.32-033.28` | `ErrorKind.DATE` |
| `85.07.30-000.28` | `ErrorKind.STRUCTURE` |
| `85.07.30-033.2` | `ErrorKind.LENGTH` |
| `85.07.30-033.2x` | `ErrorKind.CHARACTERS` |
| `20.01.01-001.37` | `None` |
| `00.01.01-001.05` | `None` |
| `85.27.30-033.71` | `None` |
| `85.47.30-033.17` | `None` |
| `85.00.00-001.38` | `None` |
| `85.13.01-001.00` | `ErrorKind.DATE` |
| `85.07.30-000.61` | `ErrorKind.STRUCTURE` |
| `§5.07.30-033.28` | `ErrorKind.CHARACTERS` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated, immutable value: `BelgiqueNumeroDeRegistreNational(value)` or `BelgiqueNumeroDeRegistreNational.parse(value)` (raise `IdentifierError`), `BelgiqueNumeroDeRegistreNational.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_belgique_numero_de_registre_national)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
