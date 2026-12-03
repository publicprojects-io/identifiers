"""
Tests for publicprojects_costa_rica_cedula_de_identidad.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_costa_rica_cedula_de_identidad import (
    CostaRicaCedulaDeIdentidad,
    ErrorKind,
    IdentifierError,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("1-0613-0584", None),
    ("1-613-584", None),
    ("0106130584", None),
    ("0006130584", ErrorKind.STRUCTURE),
    ("10613058", ErrorKind.LENGTH),
    ("\u00a7-0613-0584", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("1-0613-0584", None)
    assert is_valid("1-0613-0584")
    number = CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
    assert number.value == compact("1-0613-0584") == "106130584"
    assert str(number) == number.value
    assert CostaRicaCedulaDeIdentidad("1-0613-0584") == number
    assert CostaRicaCedulaDeIdentidad.try_parse("1-0613-0584") == number
    assert hash(CostaRicaCedulaDeIdentidad.parse(compact("1-0613-0584"))) == hash(number)
    assert not number < CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
    assert {number, CostaRicaCedulaDeIdentidad.parse("1-0613-0584")} == {number}
    assert repr(number) == f"CostaRicaCedulaDeIdentidad({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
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
        assert CostaRicaCedulaDeIdentidad.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            CostaRicaCedulaDeIdentidad.parse(value)
        assert raised.value.kind is expected
        assert CostaRicaCedulaDeIdentidad.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("1-0613-0584")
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
            CostaRicaCedulaDeIdentidad.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            CostaRicaCedulaDeIdentidad.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a7-0613-0584", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        CostaRicaCedulaDeIdentidad.parse("\u00a7-0613-0584")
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


def test_reads_the_dashed_form() -> None:
    # The dashed form with short parts is zero-padded to nine digits.
    assert compact("1-613-584") == "106130584"
    # That padded form is then accepted.
    expect("1-613-584", None)
    # Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    assert compact("\u00a01-613-584\u3000") == "106130584"
    expect("\u00a01-613-584\u3000", None)
    expect("\u001c1-613-584", ErrorKind.CHARACTERS)
    # The ten-digit form with a leading zero is accepted.
    expect("0106130584", None)
    # After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("10613058", ErrorKind.LENGTH)
