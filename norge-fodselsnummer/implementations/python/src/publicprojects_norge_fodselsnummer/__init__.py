"""
Validate the Birth Number / 11-digit Personal ID of Norway (Fødselsnummer).

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
personal/serial number — odd for males, even for females. The final two digits are check digits
computed using a weighted Modulus-11.

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7
6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is
never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit
of the month. The century comes from the individual number and the year.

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

    from publicprojects_norge_fodselsnummer import (
        NorgeFodselsnummer,
        validate,
    )

    validate("01010750160")  # None
    number = NorgeFodselsnummer.parse("01010750160")
    number.value  # "01010750160"

This package is the Python twin of the Rust crate norge-fodselsnummer: same rules, same error kinds,
same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "NorgeFodselsnummer",
    "compact",
    "is_valid",
    "validate",
]

__version__ = "0.1.1"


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
    Raised by :meth:`NorgeFodselsnummer.parse` for a value that :func:`validate` rejects.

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
    Validate a Birth Number / 11-digit Personal ID (Norway). The value is first reduced to its
    compact form; the rules then run in order and the first one broken is returned.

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

    :func:`validate` calls this first, and :class:`NorgeFodselsnummer` stores its result. It never
    fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class NorgeFodselsnummer:
    """
    A Birth Number / 11-digit Personal ID (Norway) that has passed validate, held in its compact
    form.

    Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights
    3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be
    10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the
    first digit of the month. The century comes from the individual number and the year.

    Constructing one validates first (``NorgeFodselsnummer(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> NorgeFodselsnummer:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> NorgeFodselsnummer | None:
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
        return f"NorgeFodselsnummer({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, NorgeFodselsnummer):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, NorgeFodselsnummer):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("NorgeFodselsnummer is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("NorgeFodselsnummer is immutable")

    def __reduce__(self) -> tuple[type[NorgeFodselsnummer], tuple[str]]:
        return (NorgeFodselsnummer, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:9] individual number, d[9] and d[10] check digits.
    d = _digits_of(s)
    # Positions 1-2 are the day and 3-4 the month of birth.
    day = _field(s[0:2])
    month = _field(s[2:4])
    # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    # to the day; remove it to get the real day.
    if day > 40:
        day -= 40
    # An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if month > 40:
        month -= 40
    # Positions 5-6 are the year within the century.
    yy = _field(s[4:6])
    # Positions 7-9 are the individual number; its range, together with the year, fixes the
    # century of birth.
    serial = _field(s[6:9])
    # Allocation rules:
    #   000-499 -> 1900-1999
    #   500-749 with year 54-99 -> 1854-1899
    #   900-999 with year 40-99 -> 1940-1999
    #   500-999 with year 00-39 -> 2000-2039
    # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    # birth year cannot be determined and the number is reported as Date.
    if serial < 500:
        century = 1900
    elif serial < 750 and yy >= 54:
        century = 1800
    elif serial >= 900 and yy >= 40:
        century = 1900
    elif yy < 40:
        century = 2000
    else:
        return ErrorKind.DATE
    # The resulting full date must exist, leap years included (else Date).
    if not _is_calendar_date(century + yy, month, day):
        return ErrorKind.DATE

    # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    # written as 0. A result of 10 is kept as 10 so it can be rejected below.
    def k(weights: list[int]) -> int:
        n = 11 - _weighted_sum(d, weights) % 11
        return 0 if n == 11 else n

    # The first check digit (position 10) covers the nine date and individual digits.
    k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2])
    # The second check digit (position 11) covers those nine plus the first check digit.
    k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])
    # Both must match their positions, and neither may be 10, because individual numbers
    # that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10:
        return None
    return ErrorKind.CHECKSUM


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


def _digits_of(s: str) -> list[int]:
    """The value of each character of an all-digit string."""
    return [ord(c) - 48 for c in s]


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


def _weighted_sum(digits: list[int], weights: list[int]) -> int:
    """The sum of each digit times its weight, over as many digits as both lists have."""
    return sum(d * w for d, w in zip(digits, weights, strict=False))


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
