# al-kuwayt-al-raqm-al-madani-with-python

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-al-kuwayt-al-raqm-al-madani
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_al_kuwayt_al_raqm_al_madani`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("290011501239")  # None
is_valid("290011501239")  # True

# A malformed value fails with the rule it broke.
validate("§90011501239") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import is_valid, validate

typed = "290011501239"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§90011501239")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import AlKuwaytAlRaqmAlMadani

number = AlKuwaytAlRaqmAlMadani.parse("290011501239")
assert number.value == "290011501239"
assert str(number) == "290011501239"
assert f"stored {len(number.value)} characters" == "stored 12 characters"
```

### 4. Normalize before storing

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import compact

assert compact("290011501239") == "290011501239"
```

### 5. Check many values at once

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import is_valid, validate

inputs = ["290011501239", "§90011501239", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["290011501239"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_al_kuwayt_al_raqm_al_madani import (
    AlKuwaytAlRaqmAlMadani,
    ErrorKind,
    IdentifierError,
)

try:
    AlKuwaytAlRaqmAlMadani.parse("§90011501239")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert AlKuwaytAlRaqmAlMadani.try_parse("§90011501239") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `None` |
| `29001150123` | `ErrorKind.LENGTH` |
| `190011501239` | `ErrorKind.STRUCTURE` |
| `290013501239` | `ErrorKind.DATE` |
| `290011501238` | `ErrorKind.CHECKSUM` |
| `290011501247` | `None` |
| `000000000027` | `ErrorKind.STRUCTURE` |
| `§90011501239` | `ErrorKind.CHARACTERS` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `29001150123` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `290013501239` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated, immutable value: `AlKuwaytAlRaqmAlMadani(value)` or `AlKuwaytAlRaqmAlMadani.parse(value)` (raise `IdentifierError`), `AlKuwaytAlRaqmAlMadani.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_al_kuwayt_al_raqm_al_madani)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
