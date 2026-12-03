"""
Tests for publicprojects_slovensko_rodne_cislo.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_slovensko_rodne_cislo import (
    ErrorKind,
    IdentifierError,
    SlovenskoRodneCislo,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("736028/5163", None),
    ("710319/2745", None),
    ("535319/123", None),
    ("710319/2746", ErrorKind.CHECKSUM),
    ("711319/2745", ErrorKind.DATE),
    ("710319/123", ErrorKind.STRUCTURE),
    ("71031927", ErrorKind.LENGTH),
    ("530101/123", None),
    ("540101/123", ErrorKind.STRUCTURE),
    ("047101/0012", None),
    ("800101/0040", None),
    ("010229/0016", ErrorKind.DATE),
    ("736028/5164", ErrorKind.CHECKSUM),
    ("\u00a736028/5163", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("736028/5163", None)
    assert is_valid("736028/5163")
    number = SlovenskoRodneCislo.parse("736028/5163")
    assert number.value == compact("736028/5163") == "7360285163"
    assert str(number) == number.value
    assert SlovenskoRodneCislo("736028/5163") == number
    assert SlovenskoRodneCislo.try_parse("736028/5163") == number
    assert hash(SlovenskoRodneCislo.parse(compact("736028/5163"))) == hash(number)
    assert not number < SlovenskoRodneCislo.parse("736028/5163")
    assert {number, SlovenskoRodneCislo.parse("736028/5163")} == {number}
    assert repr(number) == f"SlovenskoRodneCislo({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = SlovenskoRodneCislo.parse("736028/5163")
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
        assert SlovenskoRodneCislo.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            SlovenskoRodneCislo.parse(value)
        assert raised.value.kind is expected
        assert SlovenskoRodneCislo.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("736028/5163")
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
            SlovenskoRodneCislo.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            SlovenskoRodneCislo.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a736028/5163", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        SlovenskoRodneCislo.parse("\u00a736028/5163")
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


def test_checks_nine_digit_overflow_month_and_mod11() -> None:
    expect("530101/123", None)
    expect("540101/123", ErrorKind.STRUCTURE)
    expect("047101/0012", None)
    expect("800101/0040", None)
    expect("010229/0016", ErrorKind.DATE)
    expect("736028/5164", ErrorKind.CHECKSUM)
