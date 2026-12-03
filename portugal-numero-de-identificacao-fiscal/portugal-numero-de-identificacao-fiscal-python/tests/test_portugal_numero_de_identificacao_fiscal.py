"""
Tests for publicprojects_portugal_numero_de_identificacao_fiscal.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_portugal_numero_de_identificacao_fiscal import (
    ErrorKind,
    IdentifierError,
    PortugalNumeroDeIdentificacaoFiscal,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("123456789", None),
    ("123456788", ErrorKind.CHECKSUM),
    ("12345678", ErrorKind.LENGTH),
    ("12345678x", ErrorKind.CHARACTERS),
    ("200000080", None),
    ("200000020", None),
    ("123456780", ErrorKind.CHECKSUM),
    ("\u00a723456789", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("123456789", None)
    assert is_valid("123456789")
    number = PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
    assert number.value == compact("123456789") == "123456789"
    assert str(number) == number.value
    assert PortugalNumeroDeIdentificacaoFiscal("123456789") == number
    assert PortugalNumeroDeIdentificacaoFiscal.try_parse("123456789") == number
    assert hash(PortugalNumeroDeIdentificacaoFiscal.parse(compact("123456789"))) == hash(number)
    assert not number < PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
    assert {number, PortugalNumeroDeIdentificacaoFiscal.parse("123456789")} == {number}
    assert repr(number) == f"PortugalNumeroDeIdentificacaoFiscal({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = PortugalNumeroDeIdentificacaoFiscal.parse("123456789")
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
        assert PortugalNumeroDeIdentificacaoFiscal.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            PortugalNumeroDeIdentificacaoFiscal.parse(value)
        assert raised.value.kind is expected
        assert PortugalNumeroDeIdentificacaoFiscal.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("123456789")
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
            PortugalNumeroDeIdentificacaoFiscal.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            PortugalNumeroDeIdentificacaoFiscal.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a723456789", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        PortugalNumeroDeIdentificacaoFiscal.parse("\u00a723456789")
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


def test_checks_ten_and_eleven_map_to_zero() -> None:
    expect("123456789", None)
    expect("200000080", None)
    expect("200000020", None)
    expect("123456780", ErrorKind.CHECKSUM)
