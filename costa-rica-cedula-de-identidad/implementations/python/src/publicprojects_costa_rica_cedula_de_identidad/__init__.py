"""
Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona Física)).

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits,
written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes
padded. It has no check digit, so only the parts and their lengths can be checked.

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written
with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero)
are required. There is no check digit.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_costa_rica_cedula_de_identidad import (
        CostaRicaCedulaDeIdentidad,
        validate,
    )

    validate("1-0613-0584")  # None
    number = CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
    number.value  # "106130584"

This package is the Python twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "CostaRicaCedulaDeIdentidad",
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

    #: The check digit or check letter does not match. Never reported by this identifier; it exists
    #: so that every identifier package has the same error kinds.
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
    Raised by :meth:`CostaRicaCedulaDeIdentidad.parse` for a value that :func:`validate` rejects.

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
    Validate a Identity Card Number (Costa Rica). The value is first reduced to its compact form;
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
    The identifier as the validator reads it: separators removed (keeps nothing but digits; the
    written form P-TTTT-AAAA is checked part by part); nothing else is touched.

    :func:`validate` calls this first, and :class:`CostaRicaCedulaDeIdentidad` stores its result. It
    never fails on a string: validation, not normalization, decides whether a value is acceptable.
    Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class CostaRicaCedulaDeIdentidad:
    """
    A Identity Card Number (Costa Rica) that has passed validate, held in its compact form.

    A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
    Written with dashes, each part is checked; written as one number, nine digits (or ten with a
    leading zero) are required. There is no check digit.

    Constructing one validates first (``CostaRicaCedulaDeIdentidad(value)`` and :meth:`parse` raise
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
    def parse(cls, value: str) -> CostaRicaCedulaDeIdentidad:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> CostaRicaCedulaDeIdentidad | None:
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
        return f"CostaRicaCedulaDeIdentidad({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, CostaRicaCedulaDeIdentidad):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, CostaRicaCedulaDeIdentidad):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("CostaRicaCedulaDeIdentidad is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("CostaRicaCedulaDeIdentidad is immutable")

    def __reduce__(self) -> tuple[type[CostaRicaCedulaDeIdentidad], tuple[str]]:
        return (CostaRicaCedulaDeIdentidad, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    # (else Length).
    shape = _check_digits(s, 9, 10)
    if shape is not None:
        return shape
    # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    # with 0 has no place for its extra digit, so it is a Structure error.
    if len(s) == 10:
        if not s.startswith("0"):
            return ErrorKind.STRUCTURE
        s = s[1:]
    # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    # is no check digit to apply.
    return ErrorKind.STRUCTURE if s.startswith("0") else None


def _compact_unchecked(value: str) -> str:
    # Trim white space as Rust's str::trim does (the Unicode White_Space set). Python's
    # default str.strip would also remove U+001C to U+001F, so the exact set is passed.
    trimmed = value.strip(
        "\t\n\v\f\r \x85\xa0\u1680\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008"
        "\u2009\u200a\u2028\u2029\u202f\u205f\u3000"
    )
    # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    parts = trimmed.split("-")
    # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    # at most four digits each (the leading zeros are often omitted when written).
    if (
        len(parts) == 3
        and all(_is_digits(p) for p in parts)
        and len(parts[0]) == 1
        and len(parts[1]) <= 4
        and len(parts[2]) <= 4
    ):
        # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
    # Any other written form: just remove separators and let the validator judge it.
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
