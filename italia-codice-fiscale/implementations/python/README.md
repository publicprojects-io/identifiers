# italia-codice-fiscale-with-python

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-italia-codice-fiscale
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_italia_codice_fiscale`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_italia_codice_fiscale import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("RSSMRA85T10A562S")  # None
is_valid("RSSMRA85T10A562S")  # True

# A malformed value fails with the rule it broke.
validate("§SSMRA85T10A562S") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_italia_codice_fiscale import is_valid, validate

typed = "RSSMRA85T10A562S"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_italia_codice_fiscale import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§SSMRA85T10A562S")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_italia_codice_fiscale import ItaliaCodiceFiscale

number = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
assert number.value == "RSSMRA85T10A562S"
assert str(number) == "RSSMRA85T10A562S"
assert f"stored {len(number.value)} characters" == "stored 16 characters"
```

### 4. Normalize before storing

```python
from publicprojects_italia_codice_fiscale import compact

assert compact("RSSMRA85T10A562S") == "RSSMRA85T10A562S"
```

### 5. Check many values at once

```python
from publicprojects_italia_codice_fiscale import is_valid, validate

inputs = ["RSSMRA85T10A562S", "§SSMRA85T10A562S", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["RSSMRA85T10A562S"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_italia_codice_fiscale import ErrorKind, IdentifierError, ItaliaCodiceFiscale

try:
    ItaliaCodiceFiscale.parse("§SSMRA85T10A562S")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert ItaliaCodiceFiscale.try_parse("§SSMRA85T10A562S") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `None` |
| `RSSMRA85T10A562T` | `ErrorKind.CHECKSUM` |
| `RSSMRA85F10A562S` | `ErrorKind.DATE` |
| `RSSMRA85T32A562S` | `ErrorKind.DATE` |
| `1SSMRA85T10A562S` | `ErrorKind.STRUCTURE` |
| `RSSMRA85T10A562` | `ErrorKind.LENGTH` |
| `rssmra85t10a562s` | `ErrorKind.CHARACTERS` |
| `RSSMRA62B25E205I` | `None` |
| `RSSMRA62B25E205Y` | `ErrorKind.CHECKSUM` |
| `RSSMRA85T50A562W` | `None` |
| `RSSMRA85T10A56NH` | `None` |
| `RSSMRA85G10A562S` | `ErrorKind.DATE` |
| `RSSMRA85B70A562S` | `ErrorKind.DATE` |
| `RSSMRA85T101562S` | `ErrorKind.STRUCTURE` |
| `§SSMRA85T10A562S` | `ErrorKind.CHARACTERS` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated, immutable value: `ItaliaCodiceFiscale(value)` or `ItaliaCodiceFiscale.parse(value)` (raise `IdentifierError`), `ItaliaCodiceFiscale.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_italia_codice_fiscale)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
