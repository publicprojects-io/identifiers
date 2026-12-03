"""
Validate the Personal Identity Number of Sweden (Personnummer).

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is
the individual serial number whose third digit is odd for males and even for females, and Q is a
Luhn check digit.

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form,
and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks
someone aged 100 or more is a separator here.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``DATE``: the embedded date of birth is not a real calendar date.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_sverige_personnummer import (
        SverigePersonnummer,
        validate,
    )

    validate("811218-9876")  # None
    number = SverigePersonnummer.parse("811218-9876")
    number.value  # "8112189876"

This package is the Python twin of the Rust crate sverige-personnummer: same rules, same error
kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "SverigePersonnummer",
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

    #: An embedded date of birth that is not a real calendar date. For this identifier: the embedded
    #: date of birth is not a real calendar date.
    DATE = "Date"

    #: Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    #: serial). Never reported by this identifier; it exists so that every identifier package has
    #: the same error kinds.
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
    Raised by :meth:`SverigePersonnummer.parse` for a value that :func:`validate` rejects.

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
    Validate a Personal Identity Number (Sweden). The value is first reduced to its compact form;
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
    The identifier as the validator reads it: separators removed (also removes "+"); nothing else is
    touched.

    :func:`validate` calls this first, and :class:`SverigePersonnummer` stores its result. It never
    fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class SverigePersonnummer:
    """
    A Personal Identity Number (Sweden) that has passed validate, held in its compact form.

    Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
    form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+"
    that marks someone aged 100 or more is a separator here.

    Constructing one validates first (``SverigePersonnummer(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> SverigePersonnummer:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> SverigePersonnummer | None:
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
        return f"SverigePersonnummer({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, SverigePersonnummer):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, SverigePersonnummer):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("SverigePersonnummer is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("SverigePersonnummer is immutable")

    def __reduce__(self) -> tuple[type[SverigePersonnummer], tuple[str]]:
        return (SverigePersonnummer, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), ten or twelve of them (else Length).
    shape = _check_digits(s, 10, 12)
    if shape is not None:
        return shape
    # The twelve-digit form only adds the two century digits in front, so dropping them gives
    # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    ten = s[2:] if len(s) == 12 else s
    # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    mm = _field(ten[2:4])
    dd = _field(ten[4:6])
    # A samordningsnummer (coordination number, for people not registered as residents)
    # adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60:
        dd -= 60
    # With a four-digit year the full calendar date can be checked, leap years included.
    # With only YY the century is unknown, so just the month and day ranges are checked.
    if len(s) == 12:
        date_ok = _is_calendar_date(_field(s[0:4]), mm, dd)
    else:
        date_ok = 1 <= mm <= 12 and 1 <= dd <= 31
    # An impossible date is reported as Date.
    if not date_ok:
        return ErrorKind.DATE
    # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    # ten digits; the century digits of the long form are not part of it.
    return None if _luhn_valid(ten) else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Remove the usual separators, and also "+", which in the printed form replaces "-" for
    # people aged 100 or more and so carries no information the digits need.
    return _strip_separators(value).replace("+", "")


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


def _check_digits(s: str, *lengths: int) -> ErrorKind | None:
    """Every character a digit (else ``CHARACTERS``), and one of the allowed lengths (else
    ``LENGTH``); None when both hold."""
    if not _is_digits(s):
        return ErrorKind.CHARACTERS
    if len(s) not in lengths:
        return ErrorKind.LENGTH
    return None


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


def _luhn_valid(digits: str) -> bool:
    """True when ``digits`` (check digit last) passes the Luhn check (ISO/IEC 7812-1)."""
    if not _is_digits(digits):
        return False
    total = 0
    for i, c in enumerate(reversed(digits)):
        d = ord(c) - 48
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0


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
