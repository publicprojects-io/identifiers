"""
Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit
is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space
counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is
11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11
(10 is A, 11 is 0).

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_hong_kong_identity_card import (
        HongKongIdentityCard,
        validate,
    )

    validate("A123456(3)")  # None
    number = HongKongIdentityCard.parse("A123456(3)")
    number.value  # "A1234563"

This package is the Python twin of the Rust crate hong-kong-identity-card: same rules, same error
kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "HongKongIdentityCard",
    "IdentifierError",
    "compact",
    "is_valid",
    "validate",
]

__version__ = "0.1.0"


class ErrorKind(enum.Enum):
    """
    Why an identifier failed validation: which rule it broke.

    :func:`validate` reports the first rule broken. The members are the same in every
    identifier package of this family, and match the Rust crates' ``Error`` variants; a
    member's value is the Rust variant name. A member carries no part of the rejected input,
    so it is safe to log.
    """

    #: Characters that cannot appear in this identifier. For this identifier: a character outside
    #: the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or
    #: a symbol.
    CHARACTERS = "Characters"

    #: The wrong number of characters. For this identifier: too few or too many characters once
    #: separators are removed.
    LENGTH = "Length"

    #: The check digit or check letter does not match. For this identifier: the check digit or check
    #: letter does not match the rest of the number, which usually means a typing mistake.
    CHECKSUM = "Checksum"

    #: An embedded date of birth that is not a real calendar date. Never reported by this
    #: identifier; it exists so that every identifier package has the same error kinds.
    DATE = "Date"

    #: Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    #: serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix, a
    #: reserved block, a region code that does not exist, or a serial that is never issued.
    STRUCTURE = "Structure"

    @property
    def description(self) -> str:
        """
        A short lower-case description of the rule, the same text as the Rust crate's
        ``Display``. It never contains any part of the input.
        """
        return _DESCRIPTIONS[self]


_DESCRIPTIONS: dict[ErrorKind, str] = {
    ErrorKind.CHARACTERS: "characters that cannot appear in this identifier",
    ErrorKind.LENGTH: "the wrong number of characters",
    ErrorKind.CHECKSUM: "the check digit or check letter does not match",
    ErrorKind.DATE: "an embedded date that is not a real calendar date",
    ErrorKind.STRUCTURE: "a structural rule of the scheme is broken",
}


class IdentifierError(ValueError):
    """
    Raised by :meth:`HongKongIdentityCard.parse` for a value that :func:`validate` rejects.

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
        raise TypeError(f"expected str, got {type(value).__name__}")


def validate(value: str) -> ErrorKind | None:
    """
    Validate a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to its compact
    form; the rules then run in order and the first one broken is returned.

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
    The identifier as the validator reads it: separators removed (also removes the brackets around
    the check digit); nothing else is touched.

    :func:`validate` calls this first, and :class:`HongKongIdentityCard` stores its result. It never
    fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class HongKongIdentityCard:
    """
    A Hong Kong Identity Card Number (Hong Kong) that has passed validate, held in its compact form.

    One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
    letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum
    modulo 11 (10 is A, 11 is 0).

    Constructing one validates first (``HongKongIdentityCard(value)`` and :meth:`parse` raise
    :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one proves the value is
    well formed. Instances are immutable. Equality, hashing and ordering use the compact form, so
    two spellings of the same identifier are equal.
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
    def parse(cls, value: str) -> HongKongIdentityCard:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> HongKongIdentityCard | None:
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
        return f"HongKongIdentityCard({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, HongKongIdentityCard):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, HongKongIdentityCard):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("HongKongIdentityCard is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("HongKongIdentityCard is immutable")

    def __reduce__(self) -> tuple[type[HongKongIdentityCard], tuple[str]]:
        return (HongKongIdentityCard, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only upper-case letters and digits remain once separators and brackets are removed.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The number of leading letters: one for most cards, two for some later series.
    letters = 0
    while letters < len(s) and "A" <= s[letters] <= "Z":
        letters += 1
    # The layout: one or two letters, then six digits, then the check character (a digit or
    # A for the value 10), so the total length is the letter count plus seven.
    shape = (
        1 <= letters <= 2
        and len(s) == letters + 7
        and _is_digits(s[letters : letters + 6])
        and ("0" <= s[-1] <= "9" or s[-1] == "A")
    )
    # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if not shape:
        return ErrorKind.STRUCTURE if 8 <= len(s) <= 9 else ErrorKind.LENGTH

    # Letter values: A is 10 through Z at 35.
    def letter(c: str) -> int:
        return ord(c) - 65 + 10

    # The checksum always uses two letter slots. With one letter the empty first slot counts
    # as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    # letter.
    values = [36 if letters == 1 else letter(s[0]), letter(s[letters - 1])]
    # Then the six digits, giving eight values in all.
    values.extend(_digits_of(s[letters : letters + 6]))
    # The eight values are weighted 9 down to 2 from the left.
    total = _weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    # 1 to 9 are written as that digit.
    n = 11 - total % 11
    expected = "0" if n == 11 else "A" if n == 10 else chr(48 + n)
    # The computed character must equal the last character, else Checksum.
    return None if expected == s[-1] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Remove the usual separators, then the brackets printed around the check digit, so
    # "A123456(3)" becomes "A1234563".
    return _strip_separators(value).replace("(", "").replace(")", "")


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _strip_separators(value: str) -> str:
    """The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    touched."""
    return "".join(c for c in value if c not in " .-/")


def _is_digits(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit."""
    return s != "" and all("0" <= c <= "9" for c in s)


def _is_upper_alnum(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit or upper-case
    letter."""
    return s != "" and all("0" <= c <= "9" or "A" <= c <= "Z" for c in s)


def _digits_of(s: str) -> list[int]:
    """The value of each character of an all-digit string."""
    return [ord(c) - 48 for c in s]


def _weighted_sum(digits: list[int], weights: list[int]) -> int:
    """The sum of each digit times its weight, over as many digits as both lists have."""
    return sum(d * w for d, w in zip(digits, weights, strict=False))
