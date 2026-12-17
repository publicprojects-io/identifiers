# turkiye-tc-kimlik-numarasi-with-python

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-turkiye-tc-kimlik-numarasi
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_turkiye_tc_kimlik_numarasi`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_turkiye_tc_kimlik_numarasi import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("10000000146")  # None
is_valid("10000000146")  # True

# A malformed value fails with the rule it broke.
validate("§0000000146") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_turkiye_tc_kimlik_numarasi import is_valid, validate

typed = "10000000146"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_turkiye_tc_kimlik_numarasi import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§0000000146")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_turkiye_tc_kimlik_numarasi import TurkiyeTcKimlikNumarasi

number = TurkiyeTcKimlikNumarasi.parse("10000000146")
assert number.value == "10000000146"
assert str(number) == "10000000146"
assert f"stored {len(number.value)} characters" == "stored 11 characters"
```

### 4. Normalize before storing

```python
from publicprojects_turkiye_tc_kimlik_numarasi import compact

assert compact("10000000146") == "10000000146"
```

### 5. Check many values at once

```python
from publicprojects_turkiye_tc_kimlik_numarasi import is_valid, validate

inputs = ["10000000146", "§0000000146", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["10000000146"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_turkiye_tc_kimlik_numarasi import (
    ErrorKind,
    IdentifierError,
    TurkiyeTcKimlikNumarasi,
)

try:
    TurkiyeTcKimlikNumarasi.parse("§0000000146")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert TurkiyeTcKimlikNumarasi.try_parse("§0000000146") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `None` |
| `1234567890` | `ErrorKind.LENGTH` |
| `1234567890x` | `ErrorKind.CHARACTERS` |
| `00000000146` | `ErrorKind.STRUCTURE` |
| `20000000146` | `ErrorKind.CHECKSUM` |
| `§0000000146` | `ErrorKind.CHARACTERS` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1234567890` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `TurkiyeTcKimlikNumarasi` | A validated, immutable value: `TurkiyeTcKimlikNumarasi(value)` or `TurkiyeTcKimlikNumarasi.parse(value)` (raise `IdentifierError`), `TurkiyeTcKimlikNumarasi.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_turkiye_tc_kimlik_numarasi)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
