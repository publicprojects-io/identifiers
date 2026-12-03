#!/usr/bin/env python3
"""Generate one self-contained Python package per national identifier.

Each package is the Python twin of the Rust crate of the same identifier: the same rules, the
same error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra
tests come from generator/python/defs/*.py (see FORMAT.md). Packages share no code.

The output is formatted with `ruff format` when ruff is found (on PATH, or in $PYTOOLS/bin, a
virtualenv holding ruff, mypy and pytest); without it the generator warns and the output may
fail check.sh's format check.

Usage: python3 -I generator/python/generate_python.py [slug-or-def-name ...]
Output: <crate>/<crate>-python/
"""

import os
import re
import shutil
import subprocess
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

PYTHON_MIN = "3.10"
HATCHLING = "hatchling>=1.27"


# ---------------------------------------------------------------------------------------------
# Def and helper files use Python comments: "# ==== name", "# TESTS", "# ---- name: deps".

def load_sections(directory):
    out = {}
    for path in sorted(Path(directory).glob("*.py")):
        for section in re.split(r"^# ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name, body = section.split("\n", 1)
            code, _, tests = body.partition("# TESTS\n")
            out[name.strip()] = {"code": code.strip() + "\n", "tests": tests.strip()}
    return out


def load_helpers(path):
    helpers, order = {}, []
    text = Path(path).read_text(encoding="utf-8")
    for section in re.split(r"^# ---- ", text, flags=re.M)[1:]:
        header, body = section.split("\n", 1)
        name, _, deps = header.partition(":")
        helpers[name.strip()] = (deps.split(), body.strip() + "\n")
        order.append(name.strip())
    return helpers, order


def strip_comments(code):
    code = re.sub(r'""".*?"""', "", code, flags=re.S)
    return "\n".join(re.sub(r"#.*$", "", line) for line in code.split("\n"))


def used_helper_code(code, helpers, order):
    code_nc = strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"(?<![\w.]){n}\(", code_nc)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    return [helpers[n][1] for n in order if n in used]


# ---------------------------------------------------------------------------------------------
# Python text.

def pystr(v, ascii_only=True):
    """A Python string literal in ruff-format style; non-ASCII escaped unless ascii_only is False."""
    quote = "'" if '"' in v and "'" not in v else '"'
    out = []
    for ch in v:
        o = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == quote:
            out.append("\\" + quote)
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif ch == "\r":
            out.append("\\r")
        elif o < 32 or o == 127:
            out.append(f"\\x{o:02x}")
        elif o < 127 or (not ascii_only and ch.isprintable()):
            out.append(ch)
        elif o < 0x10000:
            out.append(f"\\u{o:04x}")
        else:
            out.append(f"\\U{o:08x}")
    return quote + "".join(out) + quote


def doc_text(text):
    return text.replace("\\", "\\\\").replace('"""', '\\"\\"\\"')


def docstring(text, pad=""):
    """A docstring wrapped at 100 columns."""
    body = wrap(doc_text(text), pad)
    if len(pad) + 3 + len(body.strip()) + 3 <= 100 and "\n" not in body:
        return f'{pad}"""{body.strip()}"""'
    return f'{pad}"""\n{body}\n{pad}"""'


def width(text):
    """Display width as ruff measures line length: wide East Asian characters count two."""
    return sum(2 if unicodedata.east_asian_width(ch) in "WF" else 1 for ch in text)


def wrap(text, prefix, limit=100):
    """lang_common.wrap, measuring display width so that lines with CJK text stay within limit."""
    out, line = [], prefix
    for word in text.split():
        if width(line) + width(word) + 1 > limit and line.strip() != prefix.strip():
            out.append(line.rstrip())
            line = prefix
        line += ("" if line == prefix else " ") + word
    out.append(line.rstrip())
    return "\n".join(out)


def comment(text, pad=""):
    return wrap(text, pad + "# ")


def para(text, pad=""):
    """A documentation paragraph wrapped at 100 columns."""
    return wrap(doc_text(text), pad)


def bullet(text, pad=""):
    """A reStructuredText list item wrapped at 100 columns, with a hanging indent."""
    return "- " + wrap(doc_text(text), pad + "  ")[len(pad) + 2 :]


def indent(text, n):
    p = " " * n
    return "\n".join(p + line if line.strip() else "" for line in text.split("\n"))


def module(c):
    return f"publicprojects_{c.lib}"


def sorted_names(names):
    """Names in ruff/isort order: constants, classes, then functions."""
    return sorted(set(names), key=lambda n: (0 if n.isupper() else 1 if n[0].isupper() else 2, n))


def import_block(mod, names):
    """A sorted import of names from mod, always parenthesised (stable under ruff format)."""
    names = sorted_names(names)
    return f"from {mod} import (\n" + "".join(f"    {n},\n" for n in names) + ")"


def readme_import(mod, names):
    """Single-line import when within the 100-column Ruff limit, else parenthesised."""
    one = f"from {mod} import {', '.join(sorted_names(names))}"
    return one if len(one) <= 100 else import_block(mod, names)


def tutorial(c, lit):
    """(title, names imported, body). lit formats a string literal."""
    ty = c.ty
    ex, bad, cex = lit(c.example), lit(c.bad), lit(c.compact_example)
    msgs = "".join(f"    ErrorKind.{k.upper()}: {lit(rs.USER_MESSAGES[k])},\n" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", ["is_valid", "validate"], f"""typed = {ex}
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)"""),
        ("2. Tell the user what is wrong", ["ErrorKind", "validate"], f"""messages = {{
{msgs}}}

error = validate({bad})
assert error is not None
assert messages[error] == {lit(rs.USER_MESSAGES["Characters"])}"""),
        ("3. Keep the validated value", [ty], f"""number = {ty}.parse({ex})
assert number.value == {cex}
assert str(number) == {cex}
assert f"stored {{len(number.value)}} characters" == "stored {len(c.compact_example)} characters\""""),
        ("4. Normalize before storing", ["compact"], f"""assert compact({ex}) == {cex}"""),
        ("5. Check many values at once", ["is_valid", "validate"], f"""inputs = [{ex}, {bad}, ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == [{ex}]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2"""),
        ("6. Catch an invalid value", ["ErrorKind", "IdentifierError", ty], f"""try:
    {ty}.parse({bad})
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert {ty}.try_parse({bad}) is None"""),
    ]


def readme_lit(v):
    return pystr(v, ascii_only=False)


def lang(c):
    ty = c.ty
    mod = module(c)
    dist = f"publicprojects-{c.crate}"
    return {
        "lang": "Python",
        "fence": "python",
        "title": c.pkg,
        "install": f"```sh\npip install {dist}\n```",
        "requirement": f"The package needs Python {PYTHON_MIN} or later and has no dependencies. Import it as `{mod}`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.",
        "quick": f"""{readme_import(mod, ["ErrorKind", "is_valid", "validate"])}

# A well-formed value passes.
validate({readme_lit(c.example)})  # None
is_valid({readme_lit(c.example)})  # True

# A malformed value fails with the rule it broke.
validate({readme_lit(c.bad)}) is ErrorKind.CHARACTERS  # True""",
        "tutorial": [(t, f"{readme_import(mod, names)}\n\n{body}") for t, names, body in tutorial(c, readme_lit)],
        "result": lambda r: "None" if r == "Ok" else f"ErrorKind.{r.upper()}",
        "kind": lambda k: f"ErrorKind.{k.upper()}",
        "api_rows": [
            ["`validate(value: str) -> ErrorKind | None`", "Check a value; on failure, name the rule it broke."],
            ["`is_valid(value: str) -> bool`", "Check a value when only yes or no matters."],
            ["`compact(value: str) -> str`", "The normalized form that is validated and stored."],
            [f"`{ty}`", f"A validated, immutable value: `{ty}(value)` or `{ty}.parse(value)` (raise `IdentifierError`), `{ty}.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form."],
            ["`ErrorKind`", "Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description."],
            ["`IdentifierError`", "Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`."],
        ] + [[f"`{n}(value: str) -> bool`", "An extra check published by the scheme; see its docstring."] for n in c.extras],
        "null_note": "A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(" + mod + ")`).",
        "design": [
            "**Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.",
        ],
        "development": "pytest                  # unit tests, worked examples and the README examples\nmypy                    # strict type check of src and tests\nruff check && ruff format --check",
        "doc_word": "docstrings",
        "package_id": dist,
        "source": f"src/{mod}/__init__.py",
        "names": {
            "compact_sig": "compact(value: str) -> str",
            "null_clause": "; raises `TypeError` only for a value that is not a `str`",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": "validate(value: str) -> ErrorKind | None",
            "valid_means": "`None`",
            "rust_map": "`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind",
        },
        "contract": [
            "`is_valid(x)` is true exactly when `validate(x)` is `None`.",
            f"`{ty}.parse(x)` (and `{ty}(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.",
            f"`{ty}.try_parse(x)` is `None` exactly when `parse` would raise.",
            "`.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.",
            "A value that is not a `str` raises `TypeError` from every function.",
        ],
    }


def source(c, pdef, helpers, order):
    ty = c.ty
    i = c.info
    code = pdef["code"]
    if not re.search(r"^def _compact_unchecked\(", code, flags=re.M):
        code += '\n\ndef _compact_unchecked(value: str) -> str:\n    """Separators removed; see compact."""\n    return _strip_separators(value)\n'
    helper_code = "\n\n".join(used_helper_code(code, helpers, order))
    errs = "\n".join(bullet(f"``{k.upper()}``: {rs.ERROR_GUIDE[k]}.") for k in c.errors)
    members = "\n\n".join(f"{wrap(lc.kind_doc(k, c.errors), '    #: ')}\n    {k.upper()} = {pystr(k)}"
                          for k, _, _ in rs.ERRORS)
    descriptions = "".join(f"    ErrorKind.{k.upper()}: {pystr(t)},\n" for k, _, t in rs.ERRORS)
    exports = ["ErrorKind", "IdentifierError", ty, "compact", "is_valid", "validate"] + c.extras
    all_list = "".join(f"    {pystr(n)},\n" for n in sorted(exports))
    ex, cex = pystr(c.example, False), pystr(c.compact_example, False)
    return f'''"""
{wrap(doc_text(f"Validate the {i['name_en']} of {i['country_en']} ({i['name']})."), "")}

{wrap(doc_text(i['description']), "")}

{wrap(doc_text(rs.md_doc(c.meta['doc'])), "")}

The rules are tried in order and the first one broken is reported:

{errs}

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from {module(c)} import (
        {ty},
        validate,
    )

    validate({ex})  # None
    number = {ty}.parse({ex})
    number.value  # {cex}

{wrap(doc_text(f"This package is the Python twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md."), "")}
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
{all_list}]

__version__ = {pystr(rs.VERSION)}


class ErrorKind(enum.Enum):
    """
    Why an identifier failed validation: which rule it broke.

    :func:`validate` reports the first rule broken. The members are the same in every
    identifier package of this family, and match the Rust crates' ``Error`` variants; a
    member's value is the Rust variant name. A member carries no part of the rejected input,
    so it is safe to log.
    """

{members}

    @property
    def description(self) -> str:
        """
        A short lower-case description of the rule, the same text as the Rust crate's
        ``Display``. It never contains any part of the input.
        """
        return _DESCRIPTIONS[self]


_DESCRIPTIONS: dict[ErrorKind, str] = {{
{descriptions}}}


class IdentifierError(ValueError):
    """
{para(f"Raised by :meth:`{ty}.parse` for a value that :func:`validate` rejects.", "    ")}

    Its :attr:`kind` names the rule broken and its message is that rule's
    :attr:`ErrorKind.description`; neither contains any part of the input, so it is safe to log.
    """

    kind: ErrorKind
    """The rule the value broke."""

    def __init__(self, kind: ErrorKind) -> None:
        super().__init__(kind.description)
        self.kind = kind

    def __reduce__(self) -> tuple[type[IdentifierError], tuple[ErrorKind]]:
        return (IdentifierError, (self.kind,))


def _require_str(value: object) -> None:
    """Raise TypeError for a value that is not a string, without echoing the value."""
    if not isinstance(value, str):
        raise TypeError(f"expected str, got {{type(value).__name__}}")


def validate(value: str) -> ErrorKind | None:
    """
{wrap(doc_text(f"Validate a {i['name_en']} ({i['country_en']}). The value is first reduced to its compact form; the rules then run in order and the first one broken is returned."), "    ")}

    Returns None when every rule passes. A passing value is well formed; it is not proof that
    the identifier was issued.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    # Separators are removed first, then the identifier's own rules run on what remains.
    return _validate_compact(_compact_unchecked(value))


def is_valid(value: str) -> bool:
    """
    True when :func:`validate` accepts the identifier.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    return validate(value) is None


def compact(value: str) -> str:
    """
{wrap(doc_text(c.compact_rule), "    ")}

{para(f":func:`validate` calls this first, and :class:`{ty}` stores its result. It never fails on a string: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once.", "    ")}

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class {ty}:
    """
{wrap(doc_text(f"A {i['name_en']} ({i['country_en']}) that has passed validate, held in its compact form."), "    ")}

{wrap(doc_text(rs.md_doc(c.meta['doc'])), "    ")}

{para(f"Constructing one validates first (``{ty}(value)`` and :meth:`parse` raise :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one proves the value is well formed. Instances are immutable. Equality, hashing and ordering use the compact form, so two spellings of the same identifier are equal.", "    ")}
    """

    __slots__ = ("_value",)

    _value: str

    def __init__(self, value: str) -> None:
        """
        Validate ``value`` and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        kind = validate(value)
        if kind is not None:
            raise IdentifierError(kind)
        object.__setattr__(self, "_value", _compact_unchecked(value))

    @classmethod
    def parse(cls, value: str) -> {ty}:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> {ty} | None:
        """
        Like :meth:`parse`, but return None instead of raising for an invalid value.

        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value) if is_valid(value) else None

    @property
    def value(self) -> str:
        """The identifier in its compact form."""
        return self._value

    def __str__(self) -> str:
        """The compact form, without separators."""
        return self._value

    def __repr__(self) -> str:
        return f"{ty}({{self._value!r}})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, {ty}):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, {ty}):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("{ty} is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("{ty} is immutable")

    def __reduce__(self) -> tuple[type[{ty}], tuple[str]]:
        return ({ty}, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


{code.strip()}


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


{helper_code.strip()}
'''.replace("\n\n\n\n", "\n\n\n")


def tests(c, pdef):
    ty = c.ty
    mod = module(c)
    extra = pdef["tests"]
    worked = "".join(f"    ({pystr(v)}, {('None' if r == 'Ok' else 'ErrorKind.' + r.upper())}),\n" for v, r in c.examples)
    names = ["ErrorKind", "IdentifierError", ty, "compact", "is_valid", "validate"]
    names += [n for n in c.extras if re.search(rf"\b{n}\(", extra)]
    ex, bad, cex = pystr(c.example), pystr(c.bad), pystr(c.compact_example)
    uses_pytest = True
    return f'''"""
Tests for {mod}.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

{"import pytest" if uses_pytest else ""}

{import_block(mod, names)}

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
{worked}]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect({ex}, None)
    assert is_valid({ex})
    number = {ty}.parse({ex})
    assert number.value == compact({ex}) == {cex}
    assert str(number) == number.value
    assert {ty}({ex}) == number
    assert {ty}.try_parse({ex}) == number
    assert hash({ty}.parse(compact({ex}))) == hash(number)
    assert not number < {ty}.parse({ex})
    assert {{number, {ty}.parse({ex})}} == {{number}}
    assert repr(number) == f"{ty}({{number.value!r}})"


def test_values_are_immutable_and_copyable() -> None:
    number = {ty}.parse({ex})
    with pytest.raises(AttributeError):
        number.value = "0"  # type: ignore[misc]
    with pytest.raises(AttributeError):
        del number._value
    assert pickle.loads(pickle.dumps(number)) == number
    assert copy.deepcopy(number) == number
    error = IdentifierError(ErrorKind.CHECKSUM)
    assert pickle.loads(pickle.dumps(error)).kind is ErrorKind.CHECKSUM


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_worked_examples(value: str, expected: ErrorKind | None) -> None:
    expect(value, expected)
    assert is_valid(value) == (expected is None)
    if expected is None:
        assert {ty}.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            {ty}.parse(value)
        assert raised.value.kind is expected
        assert {ty}.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list({ex})
    for i in range(len(chars)):
        for replacement in ["\\u00e9", "\\u20ac", "\\U0001d7d8", "\\x00", "a", "Z", "-", " "]:
            value = "".join([*chars[:i], replacement, *chars[i + 1 :]])
            assert validate(value) in (None, *ErrorKind)
            assert isinstance(compact(value), str)
    for i in range(len(chars) - 1):
        for replacement in ["\\u00e9", "\\u00df", "\\u00d1", "\\U0001d7d8"]:
            value = "".join([*chars[:i], replacement, *chars[i + 2 :]])
            assert validate(value) in (None, *ErrorKind)
    for n in range(40):
        for c in ["0", "9", "A", "\\u00e9", "\\u20ac", "\\u00a7"]:
            assert validate(c * n) in (None, *ErrorKind)
    # Lone surrogates are str values too.
    assert validate("\\ud800\\udfff") in (None, *ErrorKind)


def test_non_strings_are_programming_errors() -> None:
    for wrong in [None, 9434765919, b"bytes", ["list"]]:
        with pytest.raises(TypeError):
            validate(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            is_valid(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            compact(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            {ty}.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            {ty}.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect({bad}, ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        {ty}.parse({bad})
    assert raised.value.kind is ErrorKind.CHARACTERS
    assert str(raised.value) == ErrorKind.CHARACTERS.description
    assert "\\u00a7" not in str(raised.value)
    assert "\\u00a7" not in repr(raised.value)
    assert isinstance(raised.value, ValueError)
    assert ErrorKind.CHECKSUM.description == "the check digit or check letter does not match"
    assert list(ErrorKind) == [
        ErrorKind.CHARACTERS,
        ErrorKind.LENGTH,
        ErrorKind.CHECKSUM,
        ErrorKind.DATE,
        ErrorKind.STRUCTURE,
    ]
    assert [kind.value for kind in ErrorKind] == [
        "Characters",
        "Length",
        "Checksum",
        "Date",
        "Structure",
    ]
{"" if not extra else chr(10) + chr(10) + "# Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + chr(10) + extra + chr(10)}'''


def readme_tests(c):
    blocks, names = [], set()
    for n, (title, used, body) in enumerate(tutorial(c, pystr), 1):
        names |= set(used)
        blocks.append(f"def test_tutorial_{n}() -> None:\n    {docstring('README: ' + title).strip()}\n{indent(body, 4)}")
    return f'''"""The README's code examples, run as tests so that the README cannot drift from the code.

Generated from the same snippets as the README.
"""

from __future__ import annotations

{import_block(module(c), names)}


{(chr(10) * 3).join(blocks)}
'''


def pyproject(c):
    i = c.info
    repo = lc.REPOSITORY.format(name=c.pkg)
    desc = f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published."
    return f'''[build-system]
requires = ["{HATCHLING}"]
build-backend = "hatchling.build"

[project]
name = "publicprojects-{c.crate}"
version = "{rs.VERSION}"
description = {pystr(desc, False)}
readme = "README.md"
requires-python = ">={PYTHON_MIN}"
license = "{rs.LICENSE}"
license-files = ["LICENSE.md", "LICENSES/**/*"]
authors = [{{ name = "{lc.AUTHOR}", email = "{lc.AUTHOR_EMAIL}" }}]
keywords = ["national identifier", "validation", "check digit", "{i['iso']}"]
classifiers = [
    "Development Status :: 4 - Beta",
    "Intended Audience :: Developers",
    "Programming Language :: Python :: 3",
    "Programming Language :: Python :: 3 :: Only",
    "Topic :: Software Development :: Libraries",
    "Typing :: Typed",
]
dependencies = []

[project.urls]
Repository = "{repo}"
Specification = "{repo}/blob/main/spec/index.md"

[tool.hatch.build.targets.wheel]
packages = ["src/{module(c)}"]

[tool.pytest.ini_options]
pythonpath = ["src"]
testpaths = ["tests"]
addopts = ["--strict-markers", "--strict-config"]
filterwarnings = ["error"]

[tool.mypy]
strict = true
mypy_path = "src"
files = ["src", "tests"]

[tool.ruff]
line-length = 100
target-version = "py310"

[tool.ruff.lint]
select = ["E", "F", "W", "I", "UP", "B", "N", "RUF", "PIE", "C4"]
# Docstrings and comments quote native names and typography (en dashes, Turkish dotless i).
ignore = ["RUF002", "RUF003"]
'''


GITIGNORE = """__pycache__/
*.py[cod]
.mypy_cache/
.pytest_cache/
.ruff_cache/
.venv/
build/
dist/
*.egg-info/
"""


def find_ruff():
    tools = os.environ.get("PYTOOLS")
    if tools and (Path(tools) / "bin" / "ruff").exists():
        return str(Path(tools) / "bin" / "ruff")
    return shutil.which("ruff")


def main():
    ruff = find_ruff()
    if not ruff:
        print("warning: ruff not found (set PYTOOLS); output is not formatted", file=sys.stderr)
    defs = load_sections(HERE / "defs")
    helpers, order = load_helpers(HERE / "helpers.py")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-python"
        c.extras = re.findall(r"^def ([a-z]\w*)\(", defs[name]["code"], flags=re.M)
        out = lc.package_dir(c.crate, "python")
        L = lang(c)
        src = out / "src" / module(c)
        lc.write(out / "pyproject.toml", pyproject(c))
        lc.write(src / "__init__.py", source(c, defs[name], helpers, order))
        lc.write(src / "py.typed", "")
        lc.write(out / "tests" / f"test_{c.lib}.py", tests(c, defs[name]))
        lc.write(out / "tests" / "test_readme.py", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", GITIGNORE)
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("python"))
        lc.copy_license(out)
        if ruff:
            subprocess.run([ruff, "format", "--no-cache", "--quiet", str(out)], check=True)
        count += 1
    print(f"generated {count} Python packages")


if __name__ == "__main__":
    main()
