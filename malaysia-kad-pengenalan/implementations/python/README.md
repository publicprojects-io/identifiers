# malaysia-kad-pengenalan-with-python

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-malaysia-kad-pengenalan
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_malaysia_kad_pengenalan`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_malaysia_kad_pengenalan import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("800101-14-5678")  # None
is_valid("800101-14-5678")  # True

# A malformed value fails with the rule it broke.
validate("§00101-14-5678") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_malaysia_kad_pengenalan import is_valid, validate

typed = "800101-14-5678"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_malaysia_kad_pengenalan import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§00101-14-5678")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_malaysia_kad_pengenalan import MalaysiaKadPengenalan

number = MalaysiaKadPengenalan.parse("800101-14-5678")
assert number.value == "800101145678"
assert str(number) == "800101145678"
assert f"stored {len(number.value)} characters" == "stored 12 characters"
```

### 4. Normalize before storing

```python
from publicprojects_malaysia_kad_pengenalan import compact

assert compact("800101-14-5678") == "800101145678"
```

### 5. Check many values at once

```python
from publicprojects_malaysia_kad_pengenalan import is_valid, validate

inputs = ["800101-14-5678", "§00101-14-5678", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["800101-14-5678"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_malaysia_kad_pengenalan import ErrorKind, IdentifierError, MalaysiaKadPengenalan

try:
    MalaysiaKadPengenalan.parse("§00101-14-5678")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert MalaysiaKadPengenalan.try_parse("§00101-14-5678") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-14-5678` | `None` |
| `801301-14-5678` | `ErrorKind.DATE` |
| `800431-14-5678` | `ErrorKind.DATE` |
| `800101-14-567` | `ErrorKind.LENGTH` |
| `800101-14-567x` | `ErrorKind.CHARACTERS` |
| `990229-14-5678` | `None` |
| `800230-14-5678` | `ErrorKind.DATE` |
| `§00101-14-5678` | `ErrorKind.CHARACTERS` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `800101-14-567` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `MalaysiaKadPengenalan` | A validated, immutable value: `MalaysiaKadPengenalan(value)` or `MalaysiaKadPengenalan.parse(value)` (raise `IdentifierError`), `MalaysiaKadPengenalan.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_malaysia_kad_pengenalan)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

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

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
