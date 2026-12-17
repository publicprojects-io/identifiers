# Python validator definitions

`<crate>/defs/python.py` are the Python twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/typescript.ts` and `<crate>/defs/java.java`): one section per Rust section, same
order, same header, written with Python comments: `# ==== name`. `generate_python.py` takes each
package's names, documentation, example, compaction note and worked examples from the **Rust**
def, so the languages cannot drift; from the Python def it takes only the code and the extra
tests. The section's code is pasted at module level of `src/publicprojects_<lib>/__init__.py`,
after the public API and before the helpers, so every function is a private module function.
The def files are not importable modules (each section redefines `_validate_compact`).

## Section shape

```python
# ==== nhs-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits are allowed (else Characters), and exactly ten of them (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # Weights 10 down to 2 over the first nine digits, modulo 11.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    check = 0 if remainder == 0 else 11 - remainder
    # A check of 10 cannot be written as one digit, so such numbers are never issued.
    if check == 10 or check != d[9]:
        return ErrorKind.CHECKSUM
    return None
# TESTS
def test_rejects_a_wrong_check_digit() -> None:
    # The last digit is one more than the check digit.
    expect("9434765918", ErrorKind.CHECKSUM)
    # A valid number.
    expect("9434765919", None)
```

## Rules

- Only the `# ==== name` line is needed as a header; `# TESTS` separates the tests.
- `def _validate_compact(s: str) -> ErrorKind | None` returns `None` when valid, otherwise
  `ErrorKind.CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE` or `STRUCTURE` — exactly what the Rust
  `validate_compact` returns for the same input, for **every** input including non-ASCII; it
  must never raise. `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `def _compact_unchecked(value: str) -> str`
  with identical results (the input is always a `str`). Other private helpers keep their Rust
  name with a leading underscore (`baltic_check` -> `_baltic_check`), fully annotated. A Rust
  `pub fn` (`luhn_check_passes`) becomes a public module function of the same name, without an
  underscore, with a docstring (it is exported in `__all__` and listed in the README).
- Shared helpers (from `generator/python/helpers.py`, copied in as needed): `_strip_separators,
  _is_digits, _is_upper, _is_upper_alnum, _check_digits (s, *lengths; returns ErrorKind | None),
  _digits_of (list[int]), _number (int, saturating at the Rust u64 maximum), _field (int,
  saturating at the u32 maximum), _weighted_sum (list[int], list[int]), _modulo (str, int),
  _luhn_valid, _verhoeff_valid, _is_calendar_date, _is_month_day`. Rust `check_digits(s, &[9,
  10])?` becomes `shape = _check_digits(s, 9, 10)` then `if shape is not None: return shape`.
- A Rust closure becomes a nested function (annotated) inside the function that uses it; a
  Rust `const` inside a function becomes a lower-case local (ruff N806 rejects upper-case
  locals). Keep the code ASCII outside comments: write non-ASCII characters in strings as
  `\u00d1`-style escapes.
- **String model.** A Python `str` is a sequence of code points (Rust `chars()`), not UTF-8
  bytes. After an ASCII check (`_is_digits`, `_is_upper_alnum`, or explicit ranges), `len(s)` is
  Rust's `s.len()` and `s[i]` is Rust's byte `b[i]`. **Before** any ASCII check they differ:
  Rust `s.len()` there is `len(s.encode("utf-8"))`; Rust `s.chars().count()` is `len(s)`;
  Rust `s.as_bytes()[i]` on non-ASCII text must be ported with `s.encode("utf-8")[i]` (an int).
  A Rust slice `&s[a..b]` is only ever taken where it cannot panic, which means ASCII by then;
  check that your Python slice is taken under the same condition. Python strings may also hold
  lone surrogates; they must not make the code raise (they never appear in difftest inputs).
  The TypeScript and Java ports had the same issue (UTF-16) and are good guides.
- **ASCII only.** Never use `str.isdigit`, `isdecimal`, `isnumeric`, `isalpha`, `isalnum`,
  `isupper`, `int()` or `str.upper()`/`lower()` on unvalidated text: they accept or change
  non-ASCII characters (`int("٣")` is 3, `"ß".upper()` is "SS"). Use explicit ranges
  (`"0" <= c <= "9"`, `"A" <= c <= "Z"`), `ord(c) - 48`, and the helpers. Where Rust calls
  `to_ascii_uppercase`, write an ASCII-only conversion; where Rust calls the Unicode
  `to_uppercase`/`to_lowercase`, `str.upper()`/`lower()` is the twin (difftest will tell).
  Rust `trim()` strips Unicode `White_Space`; Python `str.strip()` also strips `\x1c`-`\x1f`,
  so pass the exact set if it matters. Rust `char::is_alphanumeric` and friends are Unicode.
- **Integers.** Python ints do not overflow. Rust `u64`/`u32` arithmetic in these defs does not
  overflow either (check it does not rely on wrapping); `rem_euclid(n)` is Python `%` (already
  non-negative for positive `n`); Rust integer `/` on non-negative values is `//`.
- Carry over every explanatory `//` comment from the Rust section as a `#` comment, adapted to
  Python. Do not write a helper name followed by `(` inside a comment or docstring.
- Python 3.10: no syntax or standard-library feature newer than 3.10 (no `except*`, no
  `typing.Self`, no `str` methods added later). `match` is allowed but plain `if` is clearer.
  The generated module imports only `enum`, `functools` and `typing.final`; validator code
  uses no imports at all.
- The generated package must pass `ruff check` (rules E, F, W, I, UP, B, N, RUF, PIE, C4; line
  length 100), `mypy --strict`, and `ruff format --check` (the generator formats it, so
  formatting of the def does not matter, but keep it close to ruff style). Annotate every
  function; use `list[int]`, `tuple[...]`, `X | None`.
- Tests after `# TESTS` are pytest functions `def test_<rust_test_name>() -> None:` pasted at
  module level of `tests/test_<lib>.py`, which imports `pytest`, `ErrorKind`, `IdentifierError`,
  the value class (`c.ty`), `compact`, `is_valid`, `validate`, and any public extra the tests
  call; it provides `expect(value: str, expected: ErrorKind | None)` (`None` means valid). Port
  every Rust test in the section, with its comments: `assert_eq!(validate(x), Ok(()))` is
  `expect(x, None)`, `Err(E::Checksum)` is `expect(x, ErrorKind.CHECKSUM)`,
  `assert_eq!(compact(x), "y")` is `assert compact(x) == "y"`. Use `"é"`-style escapes for
  non-ASCII in test strings (ruff flags confusable characters). Do not use the generated names
  `test_example_is_valid_and_every_constructor_agrees`, `test_values_are_immutable_and_copyable`,
  `test_worked_examples`, `test_compact_is_idempotent`, `test_validation_is_total`,
  `test_non_strings_are_programming_errors`, `test_errors_name_the_rule_and_never_echo_the_input`.
- Four spaces of indentation, double quotes.

## Workflow

Tools: ruff, mypy and pytest on PATH, or `PYTOOLS=<virtualenv>` holding them.

```sh
python3 -I generator/python/generate_python.py <slug-or-crate>...    # writes <crate>/implementations/python/
generator/python/check.sh $(python3 -I generator/lang_common.py python 1-europe.rs)
python3 -I generator/difftest_langs.py --lang python --work python-1 <slug-or-crate>...
```
