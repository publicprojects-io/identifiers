"""
Validate the French Social Security Number (NIR) of France (Numéro d'Identification au Répertoire
(NIR)).

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year
and month of birth, INSEE département and commune of birth, and a serial number; commonly called the
French social security number.

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97,
with 2A read as 19 and 2B as 18.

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

    from publicprojects_france_numero_d_identification_au_repertoire import (
        FranceNumeroDIdentificationAuRepertoire,
        validate,
    )

    validate("2 55 08 14 168 025 38")  # None
    number = FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38")
    number.value  # "255081416802538"

This package is the Python twin of the Rust crate france-numero-d-identification-au-repertoire: same
rules, same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "FranceNumeroDIdentificationAuRepertoire",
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
    Raised by :meth:`FranceNumeroDIdentificationAuRepertoire.parse` for a value that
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
    Validate a French Social Security Number (NIR) (France). The value is first reduced to its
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
    The identifier as the validator reads it: separators removed (also upper-cases nothing;
    Corsica's 2A and 2B must be upper case); nothing else is touched.

    :func:`validate` calls this first, and :class:`FranceNumeroDIdentificationAuRepertoire` stores
    its result. It never fails on a string: validation, not normalization, decides whether a value
    is acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class FranceNumeroDIdentificationAuRepertoire:
    """
    A French Social Security Number (NIR) (France) that has passed validate, held in its compact
    form.

    Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
    order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
    97, with 2A read as 19 and 2B as 18.

    Constructing one validates first (``FranceNumeroDIdentificationAuRepertoire(value)`` and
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
    def parse(cls, value: str) -> FranceNumeroDIdentificationAuRepertoire:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> FranceNumeroDIdentificationAuRepertoire | None:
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
        return f"FranceNumeroDIdentificationAuRepertoire({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, FranceNumeroDIdentificationAuRepertoire):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, FranceNumeroDIdentificationAuRepertoire):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("FranceNumeroDIdentificationAuRepertoire is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("FranceNumeroDIdentificationAuRepertoire is immutable")

    def __reduce__(self) -> tuple[type[FranceNumeroDIdentificationAuRepertoire], tuple[str]]:
        return (FranceNumeroDIdentificationAuRepertoire, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    # including lower case, or an empty string, is a Characters error.
    if s == "" or not all("0" <= c <= "9" or c in ("A", "B") for c in s):
        return ErrorKind.CHARACTERS
    # Thirteen-character body plus a two-digit key.
    if len(s) != 15:
        return ErrorKind.LENGTH
    # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    # may hold a letter.
    department = s[5:7]
    # Everything before and after the department must be digits, and the department itself
    # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        not _is_digits(s[:5])
        or not (_is_digits(department) or department in ("2A", "2B"))
        or not _is_digits(s[7:])
    ):
        return ErrorKind.STRUCTURE
    # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    # whole island was department 20), turning the body into a plain 13-digit number.
    body = s[:13].replace("2A", "19").replace("2B", "18")
    # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if 97 - _modulo(body, 97) == _number(s[13:]):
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


def _number(s: str) -> int:
    """The decimal value of an all-digit string; a value too large for a Rust u64 saturates,
    as the Rust twin's does."""
    n = 0
    for c in s:
        n = min(n * 10 + (ord(c) - 48), 18446744073709551615)
    return n


def _modulo(digits: str, n: int) -> int:
    """``digits`` (an all-digit string) modulo ``n``, digit by digit, as the Rust twin
    computes it."""
    r = 0
    for c in digits:
        r = (r * 10 + (ord(c) - 48)) % n
    return r
