"""
Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification Number
(FIN)).

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
(10 - remainder) through a lookup table to a letter.

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits
and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_singapore_national_registration_identity_card import (
        SingaporeNationalRegistrationIdentityCard,
        validate,
    )

    validate("S1234567D")  # None
    number = SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
    number.value  # "S1234567D"

This package is the Python twin of the Rust crate singapore-national-registration-identity-card:
same rules, same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "SingaporeNationalRegistrationIdentityCard",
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
    Raised by :meth:`SingaporeNationalRegistrationIdentityCard.parse` for a value that
    :func:`validate` rejects.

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
    Validate a National Registration Identity Card Number (NRIC) / Foreign Identification Number
    (FIN) (Singapore). The value is first reduced to its compact form; the rules then run in order
    and the first one broken is returned.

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

    :func:`validate` calls this first, and :class:`SingaporeNationalRegistrationIdentityCard` stores
    its result. It never fails on a string: validation, not normalization, decides whether a value
    is acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class SingaporeNationalRegistrationIdentityCard:
    """
    A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
    (Singapore) that has passed validate, held in its compact form.

    A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
    digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
    in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

    Constructing one validates first (``SingaporeNationalRegistrationIdentityCard(value)`` and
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
    def parse(cls, value: str) -> SingaporeNationalRegistrationIdentityCard:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> SingaporeNationalRegistrationIdentityCard | None:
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
        return f"SingaporeNationalRegistrationIdentityCard({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, SingaporeNationalRegistrationIdentityCard):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, SingaporeNationalRegistrationIdentityCard):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("SingaporeNationalRegistrationIdentityCard is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("SingaporeNationalRegistrationIdentityCard is immutable")

    def __reduce__(self) -> tuple[type[SingaporeNationalRegistrationIdentityCard], tuple[str]]:
        return (SingaporeNationalRegistrationIdentityCard, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Prefix letter, seven digits and check letter: nine characters.
    if len(s) != 9:
        return ErrorKind.LENGTH
    first = s[0]
    # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    # position 9 is a letter. Characters in the wrong places are Structure.
    if first not in "STFG" or not _is_digits(s[1:8]) or not "A" <= s[8] <= "Z":
        return ErrorKind.STRUCTURE
    # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    # from the 1900s series (S and F) for the same seven digits.
    offset = 4 if first in "TG" else 0
    # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    total = _weighted_sum(_digits_of(s[1:8]), [2, 7, 6, 5, 4, 3, 2]) + offset
    # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    table = "JZIHGFEDCBA" if first in "ST" else "XWUTRQPNMLK"
    # The looked-up letter must equal the ninth character, else Checksum.
    return None if table[total % 11] == s[8] else ErrorKind.CHECKSUM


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
