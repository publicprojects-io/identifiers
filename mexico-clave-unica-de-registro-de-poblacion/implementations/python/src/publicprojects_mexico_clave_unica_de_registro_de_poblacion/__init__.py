"""
Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de Población
(CURP)).

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first
letter of the first surname plus its first internal vowel; first letter of the second surname (or X
if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for
non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first
surname, second surname, and given name; then a disambiguating character and a trailing check digit.
Required to register with IMSS, ISSSTE, and other public health institutions.

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
consonant block, a disambiguating character, and a check digit from the position-weighted (18 down
to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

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

    from publicprojects_mexico_clave_unica_de_registro_de_poblacion import (
        MexicoClaveUnicaDeRegistroDePoblacion,
        validate,
    )

    validate("GODE561231HDFRRN00")  # None
    number = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00")
    number.value  # "GODE561231HDFRRN00"

This package is the Python twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion: same
rules, same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "MexicoClaveUnicaDeRegistroDePoblacion",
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
    Raised by :meth:`MexicoClaveUnicaDeRegistroDePoblacion.parse` for a value that :func:`validate`
    rejects.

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
    Validate a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to its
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
    The identifier as the validator reads it: separators removed (none; the value is taken exactly
    as given); nothing else is touched.

    :func:`validate` calls this first, and :class:`MexicoClaveUnicaDeRegistroDePoblacion` stores its
    result. It never fails on a string: validation, not normalization, decides whether a value is
    acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class MexicoClaveUnicaDeRegistroDePoblacion:
    """
    A Unique Population Registry Code (CURP) (Mexico) that has passed validate, held in its compact
    form.

    Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
    consonant block, a disambiguating character, and a check digit from the position-weighted (18
    down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

    Constructing one validates first (``MexicoClaveUnicaDeRegistroDePoblacion(value)`` and
    :meth:`parse` raise :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one
    proves the value is well formed. Instances are immutable. Equality, hashing and ordering use the
    compact form, so two spellings of the same identifier are equal.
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
    def parse(cls, value: str) -> MexicoClaveUnicaDeRegistroDePoblacion:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> MexicoClaveUnicaDeRegistroDePoblacion | None:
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
        return f"MexicoClaveUnicaDeRegistroDePoblacion({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, MexicoClaveUnicaDeRegistroDePoblacion):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, MexicoClaveUnicaDeRegistroDePoblacion):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("MexicoClaveUnicaDeRegistroDePoblacion is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("MexicoClaveUnicaDeRegistroDePoblacion is immutable")

    def __reduce__(self) -> tuple[type[MexicoClaveUnicaDeRegistroDePoblacion], tuple[str]]:
        return (MexicoClaveUnicaDeRegistroDePoblacion, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    # else (lower case, spaces, punctuation) is Characters.
    if s == "" or not all("0" <= c <= "9" or "A" <= c <= "Z" or c == "Ñ" for c in s):
        return ErrorKind.CHARACTERS
    # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters;
    # a Python str counts characters (code points), so len(s) is the Rust chars().count().
    if len(s) != 18:
        return ErrorKind.LENGTH
    # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if "Ñ" in s:
        return ErrorKind.STRUCTURE
    # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    # consonants of the names (five letters together), 17 a digit or letter that tells apart
    # people with the same data (and marks the century), 18 the check digit.
    shape = (
        _is_upper(s[0:4])
        and _is_digits(s[4:10])
        and s[10] in "HMX"
        and _is_upper(s[11:16])
        and _is_upper_alnum(s[16:17])
        and "0" <= s[17] <= "9"
    )
    # A character of the right kind in the wrong place is Structure.
    if not shape:
        return ErrorKind.STRUCTURE
    # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    # here, so 29 February is accepted for any year; an impossible day is Date.
    if not _is_month_day(_field(s[6:8]), _field(s[8:10])):
        return ErrorKind.DATE

    # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    def value(c: str) -> int:
        if "0" <= c <= "9":
            return ord(c) - 48
        if "A" <= c <= "N":
            return ord(c) - 65 + 10
        return ord(c) - 65 + 11

    # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    total = sum(value(c) * (18 - i) for i, c in enumerate(s[:17]))
    # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return None if (10 - total % 10) % 10 == ord(s[17]) - 48 else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # A CURP has no separators to strip, so the value is used exactly as given.
    return value


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _is_digits(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit."""
    return s != "" and all("0" <= c <= "9" for c in s)


def _is_upper(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII upper-case letter."""
    return s != "" and all("A" <= c <= "Z" for c in s)


def _is_upper_alnum(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit or upper-case
    letter."""
    return s != "" and all("0" <= c <= "9" or "A" <= c <= "Z" for c in s)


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


def _is_month_day(month: int, day: int) -> bool:
    """True when month and day could be a real day in some year: February allows 29, because
    the century of a two-digit year is not always known."""
    return _is_calendar_date(2000, month, day)
