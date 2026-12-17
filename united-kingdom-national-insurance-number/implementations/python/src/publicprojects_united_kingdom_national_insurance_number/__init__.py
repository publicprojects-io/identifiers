"""
Validate the National Insurance Number (NINO) of United Kingdom (National Insurance Number (NINO)).

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is
not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY,
MW, NC, PP, PZ, TN) are not valid NINOs.

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules
are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB,
KN, NK, NT, TN and ZZ, which are never issued.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``STRUCTURE``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a
  region code that does not exist, or a serial that is never issued.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_united_kingdom_national_insurance_number import (
        UnitedKingdomNationalInsuranceNumber,
        validate,
    )

    validate("AB 12 34 56 C")  # None
    number = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C")
    number.value  # "AB123456C"

This package is the Python twin of the Rust crate united-kingdom-national-insurance-number: same
rules, same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "UnitedKingdomNationalInsuranceNumber",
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
    Raised by :meth:`UnitedKingdomNationalInsuranceNumber.parse` for a value that :func:`validate`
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
    Validate a National Insurance Number (NINO) (United Kingdom). The value is first reduced to its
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

    :func:`validate` calls this first, and :class:`UnitedKingdomNationalInsuranceNumber` stores its
    result. It never fails on a string: validation, not normalization, decides whether a value is
    acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class UnitedKingdomNationalInsuranceNumber:
    """
    A National Insurance Number (NINO) (United Kingdom) that has passed validate, held in its
    compact form.

    Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
    rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the
    prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

    Constructing one validates first (``UnitedKingdomNationalInsuranceNumber(value)`` and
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
    def parse(cls, value: str) -> UnitedKingdomNationalInsuranceNumber:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> UnitedKingdomNationalInsuranceNumber | None:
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
        return f"UnitedKingdomNationalInsuranceNumber({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, UnitedKingdomNationalInsuranceNumber):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, UnitedKingdomNationalInsuranceNumber):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("UnitedKingdomNationalInsuranceNumber is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("UnitedKingdomNationalInsuranceNumber is immutable")

    def __reduce__(self) -> tuple[type[UnitedKingdomNationalInsuranceNumber], tuple[str]]:
        return (UnitedKingdomNationalInsuranceNumber, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if len(s) != 9:
        return ErrorKind.LENGTH

    # A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    # never used because they are easily misread.
    def first_ok(c: str) -> bool:
        return "A" <= c <= "Z" and c not in "DFIQUV"

    # Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    # digits. Position 9: the suffix A, B, C or D.
    shape = (
        first_ok(s[0])
        and first_ok(s[1])
        and s[1] != "O"
        and _is_digits(s[2:8])
        and "A" <= s[8] <= "D"
    )
    # Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    # (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if not shape or s[:2] in ("BG", "GB", "KN", "NK", "NT", "TN", "ZZ"):
        return ErrorKind.STRUCTURE
    # There is no check digit, so the shape is all that can be verified.
    return None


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
