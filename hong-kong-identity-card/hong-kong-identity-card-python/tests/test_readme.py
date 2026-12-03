"""The README's code examples, run as tests so that the README cannot drift from the code.

Generated from the same snippets as the README.
"""

from __future__ import annotations

from publicprojects_hong_kong_identity_card import (
    ErrorKind,
    HongKongIdentityCard,
    IdentifierError,
    compact,
    is_valid,
    validate,
)


def test_tutorial_1() -> None:
    """README: 1. Validate what the user typed"""
    typed = "A123456(3)"
    if validate(typed) is None:
        # Accept the value.
        pass
    assert is_valid(typed)


def test_tutorial_2() -> None:
    """README: 2. Tell the user what is wrong"""
    messages = {
        ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
        ErrorKind.LENGTH: "This number has the wrong number of characters.",
        ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
        ErrorKind.DATE: "The date of birth in this number is not a real date.",
        ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
    }

    error = validate("\u00a7123456(3)")
    assert error is not None
    assert messages[error] == "This number contains characters that are not allowed."


def test_tutorial_3() -> None:
    """README: 3. Keep the validated value"""
    number = HongKongIdentityCard.parse("A123456(3)")
    assert number.value == "A1234563"
    assert str(number) == "A1234563"
    assert f"stored {len(number.value)} characters" == "stored 8 characters"


def test_tutorial_4() -> None:
    """README: 4. Normalize before storing"""
    assert compact("A123456(3)") == "A1234563"


def test_tutorial_5() -> None:
    """README: 5. Check many values at once"""
    inputs = ["A123456(3)", "\u00a7123456(3)", ""]
    accepted = [value for value in inputs if is_valid(value)]
    assert accepted == ["A123456(3)"]

    problems = sum(1 for value in inputs if validate(value) is not None)
    assert problems == 2


def test_tutorial_6() -> None:
    """README: 6. Catch an invalid value"""
    try:
        HongKongIdentityCard.parse("\u00a7123456(3)")
    except IdentifierError as error:
        assert error.kind is ErrorKind.CHARACTERS
        assert str(error) == ErrorKind.CHARACTERS.description
    else:
        raise AssertionError("expected IdentifierError")

    assert HongKongIdentityCard.try_parse("\u00a7123456(3)") is None
