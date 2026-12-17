# senegal-carte-d-identite-biometrique-cedeao-with-python

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-senegal-carte-d-identite-biometrique-cedeao
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_senegal_carte_d_identite_biometrique_cedeao`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("1 01 19800115 12345 6")  # None
is_valid("1 01 19800115 12345 6")  # True

# A malformed value fails with the rule it broke.
validate("§ 01 19800115 12345 6") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import is_valid, validate

typed = "1 01 19800115 12345 6"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§ 01 19800115 12345 6")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import (
    SenegalCarteDIdentiteBiometriqueCedeao,
)

number = SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6")
assert number.value == "10119800115123456"
assert str(number) == "10119800115123456"
assert f"stored {len(number.value)} characters" == "stored 17 characters"
```

### 4. Normalize before storing

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import compact

assert compact("1 01 19800115 12345 6") == "10119800115123456"
```

### 5. Check many values at once

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import is_valid, validate

inputs = ["1 01 19800115 12345 6", "§ 01 19800115 12345 6", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["1 01 19800115 12345 6"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_senegal_carte_d_identite_biometrique_cedeao import (
    ErrorKind,
    IdentifierError,
    SenegalCarteDIdentiteBiometriqueCedeao,
)

try:
    SenegalCarteDIdentiteBiometriqueCedeao.parse("§ 01 19800115 12345 6")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert SenegalCarteDIdentiteBiometriqueCedeao.try_parse("§ 01 19800115 12345 6") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `None` |
| `1011980011512345` | `ErrorKind.LENGTH` |
| `30119800115123456` | `ErrorKind.STRUCTURE` |
| `10119800230123456` | `ErrorKind.DATE` |
| `21420000229000011` | `None` |
| `§ 01 19800115 12345 6` | `ErrorKind.CHARACTERS` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `1011980011512345` |
| `ErrorKind.STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `SenegalCarteDIdentiteBiometriqueCedeao` | A validated, immutable value: `SenegalCarteDIdentiteBiometriqueCedeao(value)` or `SenegalCarteDIdentiteBiometriqueCedeao.parse(value)` (raise `IdentifierError`), `SenegalCarteDIdentiteBiometriqueCedeao.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_senegal_carte_d_identite_biometrique_cedeao)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
