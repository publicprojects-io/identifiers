"""
Validate the Personal Code of Latvia (Personas kods).

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign
(0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check
digit.

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code
is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a
check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits)
modulo 11 modulo 10.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.
- ``DATE``: the embedded date of birth is not a real calendar date.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_latvija_personas_kods import (
        LatvijaPersonasKods,
        validate,
    )

    validate("161175-19997")  # None
    number = LatvijaPersonasKods.parse("161175-19997")
    number.value  # "16117519997"

This package is the Python twin of the Rust crate latvija-personas-kods: same rules, same error
kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "LatvijaPersonasKods",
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
    Raised by :meth:`LatvijaPersonasKods.parse` for a value that :func:`validate` rejects.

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
    Validate a Personal Code (Latvia). The value is first reduced to its compact form; the rules
    then run in order and the first one broken is returned.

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

    :func:`validate` calls this first, and :class:`LatvijaPersonasKods` stores its result. It never
    fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class LatvijaPersonasKods:
    """
    A Personal Code (Latvia) that has passed validate, held in its compact form.

    Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older
    code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial,
    and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten
    digits) modulo 11 modulo 10.

    Constructing one validates first (``LatvijaPersonasKods(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> LatvijaPersonasKods:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> LatvijaPersonasKods | None:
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
        return f"LatvijaPersonasKods({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, LatvijaPersonasKods):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, LatvijaPersonasKods):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("LatvijaPersonasKods is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("LatvijaPersonasKods is immutable")

    def __reduce__(self) -> tuple[type[LatvijaPersonasKods], tuple[str]]:
        return (LatvijaPersonasKods, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # New-style codes start with 32 and are otherwise random: no date and no check digit,
    # so nothing more can be verified.
    if s.startswith("32"):
        return None
    # Digit values: d[0:6] DDMMYY, d[6] century, d[7:10] serial, d[10] check digit.
    d = _digits_of(s)
    # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2:
        return ErrorKind.STRUCTURE
    # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    century = 1800 + d[6] * 100
    # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[4:6]), _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    # weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
    total = _weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
    # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    # The sum is at most 9 * 55 = 495, so 1101 - sum is positive.
    check = (1101 - total) % 11 % 10
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM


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
