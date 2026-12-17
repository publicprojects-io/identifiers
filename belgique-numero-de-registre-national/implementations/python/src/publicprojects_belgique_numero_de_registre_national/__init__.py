"""
Validate the National Register Number (NRN) of Belgium (Numéro de Registre National /
Rijksregisternummer (NRN)).

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an
unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
issued.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``DATE``: the embedded date of birth is not a real calendar date.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_belgique_numero_de_registre_national import (
        BelgiqueNumeroDeRegistreNational,
        validate,
    )

    validate("85.07.30-033.28")  # None
    number = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
    number.value  # "85073003328"

This package is the Python twin of the Rust crate belgique-numero-de-registre-national: same rules,
same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "BelgiqueNumeroDeRegistreNational",
    "ErrorKind",
    "IdentifierError",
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
    Raised by :meth:`BelgiqueNumeroDeRegistreNational.parse` for a value that :func:`validate`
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
    Validate a National Register Number (NRN) (Belgium). The value is first reduced to its compact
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
    The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

    :func:`validate` calls this first, and :class:`BelgiqueNumeroDeRegistreNational` stores its
    result. It never fails on a string: validation, not normalization, decides whether a value is
    acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class BelgiqueNumeroDeRegistreNational:
    """
    A National Register Number (NRN) (Belgium) that has passed validate, held in its compact form.

    Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
    equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
    2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed
    for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is
    never issued.

    Constructing one validates first (``BelgiqueNumeroDeRegistreNational(value)`` and :meth:`parse`
    raise :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one proves the value
    is well formed. Instances are immutable. Equality, hashing and ordering use the compact form, so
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
    def parse(cls, value: str) -> BelgiqueNumeroDeRegistreNational:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> BelgiqueNumeroDeRegistreNational | None:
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
        return f"BelgiqueNumeroDeRegistreNational({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, BelgiqueNumeroDeRegistreNational):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, BelgiqueNumeroDeRegistreNational):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("BelgiqueNumeroDeRegistreNational is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("BelgiqueNumeroDeRegistreNational is immutable")

    def __reduce__(self) -> tuple[type[BelgiqueNumeroDeRegistreNational], tuple[str]]:
        return (BelgiqueNumeroDeRegistreNational, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    month = _field(s[2:4])
    day = _field(s[4:6])
    # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    # month, giving 20-32 or 40-52. Any other month value is a Date error.
    if month > 12 and not 20 <= month <= 32 and not 40 <= month <= 52:
        return ErrorKind.DATE
    # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    # against a calendar because of these placeholder values.
    if day > 31:
        return ErrorKind.DATE
    # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    # which is a Structure error rather than a date or checksum problem.
    if _field(s[6:9]) == 0:
        return ErrorKind.STRUCTURE
    # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    check = _number(s[9:])
    base = _number(s[:9])

    # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    def expected(n: int) -> int:
        return 97 - (n % 97)

    # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    # number is valid if either form matches; neither matching is a Checksum error.
    if check == expected(base) or check == expected(2_000_000_000 + base):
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
