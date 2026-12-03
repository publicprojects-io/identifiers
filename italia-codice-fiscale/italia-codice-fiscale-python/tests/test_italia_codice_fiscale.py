"""
Tests for publicprojects_italia_codice_fiscale.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_italia_codice_fiscale import (
    ErrorKind,
    IdentifierError,
    ItaliaCodiceFiscale,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("RSSMRA85T10A562S", None),
    ("RSSMRA85T10A562T", ErrorKind.CHECKSUM),
    ("RSSMRA85F10A562S", ErrorKind.DATE),
    ("RSSMRA85T32A562S", ErrorKind.DATE),
    ("1SSMRA85T10A562S", ErrorKind.STRUCTURE),
    ("RSSMRA85T10A562", ErrorKind.LENGTH),
    ("rssmra85t10a562s", ErrorKind.CHARACTERS),
    ("RSSMRA62B25E205I", None),
    ("RSSMRA62B25E205Y", ErrorKind.CHECKSUM),
    ("RSSMRA85T50A562W", None),
    ("RSSMRA85T10A56NH", None),
    ("RSSMRA85G10A562S", ErrorKind.DATE),
    ("RSSMRA85B70A562S", ErrorKind.DATE),
    ("RSSMRA85T101562S", ErrorKind.STRUCTURE),
    ("\u00a7SSMRA85T10A562S", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("RSSMRA85T10A562S", None)
    assert is_valid("RSSMRA85T10A562S")
    number = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
    assert number.value == compact("RSSMRA85T10A562S") == "RSSMRA85T10A562S"
    assert str(number) == number.value
    assert ItaliaCodiceFiscale("RSSMRA85T10A562S") == number
    assert ItaliaCodiceFiscale.try_parse("RSSMRA85T10A562S") == number
    assert hash(ItaliaCodiceFiscale.parse(compact("RSSMRA85T10A562S"))) == hash(number)
    assert not number < ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
    assert {number, ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")} == {number}
    assert repr(number) == f"ItaliaCodiceFiscale({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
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
        assert ItaliaCodiceFiscale.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            ItaliaCodiceFiscale.parse(value)
        assert raised.value.kind is expected
        assert ItaliaCodiceFiscale.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("RSSMRA85T10A562S")
    for i in range(len(chars)):
        for replacement in ["\u00e9", "\u20ac", "\U0001d7d8", "\x00", "a", "Z", "-", " "]:
            value = "".join([*chars[:i], replacement, *chars[i + 1 :]])
            assert validate(value) in (None, *ErrorKind)
            assert isinstance(compact(value), str)
    for i in range(len(chars) - 1):
        for replacement in ["\u00e9", "\u00df", "\u00d1", "\U0001d7d8"]:
            value = "".join([*chars[:i], replacement, *chars[i + 2 :]])
            assert validate(value) in (None, *ErrorKind)
    for n in range(40):
        for c in ["0", "9", "A", "\u00e9", "\u20ac", "\u00a7"]:
            assert validate(c * n) in (None, *ErrorKind)
    # Lone surrogates are str values too.
    assert validate("\ud800\udfff") in (None, *ErrorKind)


def test_non_strings_are_programming_errors() -> None:
    for wrong in [None, 9434765919, b"bytes", ["list"]]:
        with pytest.raises(TypeError):
            validate(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            is_valid(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            compact(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            ItaliaCodiceFiscale.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            ItaliaCodiceFiscale.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a7SSMRA85T10A562S", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        ItaliaCodiceFiscale.parse("\u00a7SSMRA85T10A562S")
    assert raised.value.kind is ErrorKind.CHARACTERS
    assert str(raised.value) == ErrorKind.CHARACTERS.description
    assert "\u00a7" not in str(raised.value)
    assert "\u00a7" not in repr(raised.value)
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


# Scheme-specific cases, ported from the Rust crate's tests.


def test_covers_worked_cases() -> None:
    expect("RSSMRA62B25E205I", None)
    expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM)


def test_checks_female_day_and_omocodia() -> None:
    expect("RSSMRA85T50A562W", None)
    expect("RSSMRA85T10A56NH", None)
    expect("RSSMRA85G10A562S", ErrorKind.DATE)
    expect("RSSMRA85B70A562S", ErrorKind.DATE)
    expect("RSSMRA85T101562S", ErrorKind.STRUCTURE)
