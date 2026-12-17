"""
Tests for publicprojects_singapore_national_registration_identity_card.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_singapore_national_registration_identity_card import (
    ErrorKind,
    IdentifierError,
    SingaporeNationalRegistrationIdentityCard,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("S1234567D", None),
    ("T1234567J", None),
    ("F1234567N", None),
    ("G1234567X", None),
    ("S1234567", ErrorKind.LENGTH),
    ("01234567D", ErrorKind.STRUCTURE),
    ("F1234567D", ErrorKind.CHECKSUM),
    ("\u00a71234567D", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("S1234567D", None)
    assert is_valid("S1234567D")
    number = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
    assert number.value == compact("S1234567D") == "S1234567D"
    assert str(number) == number.value
    assert SingaporeNationalRegistrationIdentityCard("S1234567D") == number
    assert SingaporeNationalRegistrationIdentityCard.try_parse("S1234567D") == number
    assert hash(SingaporeNationalRegistrationIdentityCard.parse(compact("S1234567D"))) == hash(
        number
    )
    assert not number < SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
    assert {number, SingaporeNationalRegistrationIdentityCard.parse("S1234567D")} == {number}
    assert repr(number) == f"SingaporeNationalRegistrationIdentityCard({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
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
        assert SingaporeNationalRegistrationIdentityCard.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            SingaporeNationalRegistrationIdentityCard.parse(value)
        assert raised.value.kind is expected
        assert SingaporeNationalRegistrationIdentityCard.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("S1234567D")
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
            SingaporeNationalRegistrationIdentityCard.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            SingaporeNationalRegistrationIdentityCard.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a71234567D", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        SingaporeNationalRegistrationIdentityCard.parse("\u00a71234567D")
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
    expect("S1234567", ErrorKind.LENGTH)
    expect("01234567D", ErrorKind.STRUCTURE)
    expect("F1234567D", ErrorKind.CHECKSUM)
