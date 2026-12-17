"""
Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for
women), place of birth (4-character Belfiore code), and a final check letter. Example:
RSSMRA62B25E205I.

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables
modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before
the date is checked.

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

    from publicprojects_italia_codice_fiscale import (
        ItaliaCodiceFiscale,
        validate,
    )

    validate("RSSMRA85T10A562S")  # None
    number = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
    number.value  # "RSSMRA85T10A562S"

This package is the Python twin of the Rust crate italia-codice-fiscale: same rules, same error
kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "ItaliaCodiceFiscale",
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
    Raised by :meth:`ItaliaCodiceFiscale.parse` for a value that :func:`validate` rejects.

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
    Validate a Italian Fiscal Code (CF) (Italy). The value is first reduced to its compact form; the
    rules then run in order and the first one broken is returned.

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
    The identifier as the validator reads it: separators removed (removes spaces only); nothing else
    is touched.

    :func:`validate` calls this first, and :class:`ItaliaCodiceFiscale` stores its result. It never
    fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class ItaliaCodiceFiscale:
    """
    A Italian Fiscal Code (CF) (Italy) that has passed validate, held in its compact form.

    Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
    the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
    tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
    back before the date is checked.

    Constructing one validates first (``ItaliaCodiceFiscale(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> ItaliaCodiceFiscale:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> ItaliaCodiceFiscale | None:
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
        return f"ItaliaCodiceFiscale({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, ItaliaCodiceFiscale):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, ItaliaCodiceFiscale):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("ItaliaCodiceFiscale is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("ItaliaCodiceFiscale is immutable")

    def __reduce__(self) -> tuple[type[ItaliaCodiceFiscale], tuple[str]]:
        return (ItaliaCodiceFiscale, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Omocodia: when two people would get the same code, digits are replaced (from the right)
    # by these letters, L standing for 0, M for 1, ... V for 9.
    omocodia = "LMNPQRSTUV"
    # Month letters: A January, B February, C March, D April, E May, H June, L July,
    # M August, P September, R October, S November, T December.
    months = "ABCDEHLMPRST"
    # Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    # value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    # letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    # fixed by the decree that defines the code. Even positions use the plain value.
    odd = (
        1,
        0,
        5,
        7,
        9,
        13,
        15,
        17,
        19,
        21,
        2,
        4,
        18,
        20,
        11,
        3,
        6,
        8,
        12,
        14,
        16,
        10,
        22,
        25,
        24,
        23,
    )
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Always sixteen characters (else Length).
    if len(s) != 16:
        return ErrorKind.LENGTH

    # A "numeric" position holds a digit or, after omocodia, its replacement letter.
    def numeric(c: str) -> bool:
        return "0" <= c <= "9" or c in omocodia

    def upper(c: str) -> bool:
        return "A" <= c <= "Z"

    # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    # A letter where a number belongs, or vice versa, is a Structure error.
    shape = (
        all(upper(c) for c in s[:6])
        and numeric(s[6])
        and numeric(s[7])
        and upper(s[8])
        and numeric(s[9])
        and numeric(s[10])
        and upper(s[11])
        and all(numeric(c) for c in s[12:15])
        and upper(s[15])
    )
    if not shape:
        return ErrorKind.STRUCTURE

    # Read a numeric position back as its digit, undoing any omocodia replacement.
    def digit(c: str) -> int:
        i = omocodia.find(c)
        return i if i >= 0 else ord(c) - 48

    # Position 9 must be one of the twelve month letters; any other letter is Date.
    month = months.find(s[8])
    if month < 0:
        return ErrorKind.DATE
    # Positions 10-11 are the day of birth.
    day = digit(s[9]) * 10 + digit(s[10])
    # Women have 40 added to the day (41-71); remove it to get the real day.
    if day > 40:
        day -= 40
    # The year in positions 7-8 has no century, so the month (index + 1) and day only need
    # to exist in some year, 29 February included (else Date).
    if not _is_month_day(month + 1, day):
        return ErrorKind.DATE
    # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    # through the odd table and even positions (index 1, 3, ...) at their plain value. The
    # check is computed on the characters as written, omocodia letters included.
    total = 0
    for i, c in enumerate(s[:15]):
        # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        value = ord(c) - 48 if "0" <= c <= "9" else ord(c) - 65
        total += odd[value] if i % 2 == 0 else value
    # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return None if ord(s[15]) - 65 == total % 26 else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replace(" ", "")


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _is_upper_alnum(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit or upper-case
    letter."""
    return s != "" and all("0" <= c <= "9" or "A" <= c <= "Z" for c in s)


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


def _is_month_day(month: int, day: int) -> bool:
    """True when month and day could be a real day in some year: February allows 29, because
    the century of a two-digit year is not always known."""
    return _is_calendar_date(2000, month, day)
