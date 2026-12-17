"""
Validate the Civil Registration Number of Mongolia (Регистрийн дугаар (Registriin dugaar)).

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth
as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even
female) and a control digit whose algorithm is not published.

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date
of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male,
even female) and a control digit whose algorithm is not published.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.
- ``DATE``: the embedded date of birth is not a real calendar date.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_mongol_registriin_dugaar import (
        MongolRegistriinDugaar,
        validate,
    )

    validate("УБ90010112")  # None
    number = MongolRegistriinDugaar.parse("УБ90010112")
    number.value  # "УБ90010112"

This package is the Python twin of the Rust crate mongol-registriin-dugaar: same rules, same error
kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "MongolRegistriinDugaar",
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

    #: The check digit or check letter does not match. Never reported by this identifier; it exists
    #: so that every identifier package has the same error kinds.
    CHECKSUM = "Checksum"

    #: An embedded date of birth that is not a real calendar date. For this identifier: the embedded
    #: date of birth is not a real calendar date.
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
    Raised by :meth:`MongolRegistriinDugaar.parse` for a value that :func:`validate` rejects.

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
    Validate a Civil Registration Number (Mongolia). The value is first reduced to its compact form;
    the rules then run in order and the first one broken is returned.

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
    The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

    :func:`validate` calls this first, and :class:`MongolRegistriinDugaar` stores its result. It
    never fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class MongolRegistriinDugaar:
    """
    A Civil Registration Number (Mongolia) that has passed validate, held in its compact form.

    Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
    date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit
    (odd male, even female) and a control digit whose algorithm is not published.

    Constructing one validates first (``MongolRegistriinDugaar(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> MongolRegistriinDugaar:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> MongolRegistriinDugaar | None:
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
        return f"MongolRegistriinDugaar({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, MongolRegistriinDugaar):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, MongolRegistriinDugaar):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("MongolRegistriinDugaar is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("MongolRegistriinDugaar is immutable")

    def __reduce__(self) -> tuple[type[MongolRegistriinDugaar], tuple[str]]:
        return (MongolRegistriinDugaar, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus O-bar and straight
    # U (written as escapes to keep the code ASCII).
    letters = (
        "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041a"
        "\u041b\u041c\u041d\u041e\u04e8\u041f\u0420\u0421\u0422\u0423\u04ae\u0424"
        "\u0425\u0426\u0427\u0428\u0429\u042a\u042b\u042c\u042d\u042e\u042f"
    )

    # True when the character (one code point) is one of the 35 letters.
    def letter(c: str) -> bool:
        return c in letters

    # True when the character is an ASCII digit.
    def digit(c: str) -> bool:
        return "0" <= c <= "9"

    # A Python str is a sequence of code points, the twin of the Rust character list.
    # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    # fails too); anything else is Characters.
    if s == "" or not all(digit(c) or letter(c) for c in s):
        return ErrorKind.CHARACTERS
    # Two letters and eight digits: ten characters (not bytes), else Length.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if not (letter(s[0]) and letter(s[1]) and all(digit(c) for c in s[2:])):
        return ErrorKind.STRUCTURE
    # The eight digits, now ASCII.
    d = s[2:]
    # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    month = _field(d[2:4])
    if month > 20:
        year, month = 2000 + _field(d[:2]), month - 20
    else:
        year = 1900 + _field(d[:2])
    # The birth date must be a real day, else Date. The control digit is not checked.
    return None if _is_calendar_date(year, month, _field(d[4:6])) else ErrorKind.DATE


def _compact_unchecked(value: str) -> str:
    """Separators removed; see compact."""
    return _strip_separators(value)


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _strip_separators(value: str) -> str:
    """The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    touched."""
    return "".join(c for c in value if c not in " .-/")


def _number(s: str) -> int:
    """The decimal value of an all-digit string; a value too large for a Rust u64 saturates,
    as the Rust twin's does."""
    n = 0
    for c in s:
        n = min(n * 10 + (ord(c) - 48), 18446744073709551615)
    return n


def _field(s: str) -> int:
    """The decimal value of a short all-digit field (a day, a month, a year); saturates at the
    largest Rust u32, as the Rust twin's does."""
    return min(_number(s), 4294967295)


def _is_calendar_date(year: int, month: int, day: int) -> bool:
    """True when year, month (1 to 12) and day name a real calendar day; the year is a full
    year."""
    leap = (year % 4 == 0 and year % 100 != 0) or year % 400 == 0
    if month in (1, 3, 5, 7, 8, 10, 12):
        last = 31
    elif month in (4, 6, 9, 11):
        last = 30
    elif month == 2:
        last = 29 if leap else 28
    else:
        return False
    return 1 <= day <= last
