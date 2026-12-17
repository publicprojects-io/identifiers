"""
Validate the National Identity Document (DNI) of Peru (Documento Nacional de Identidad (DNI)).

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the
weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
"65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum
modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of
`KJIHGFEDCBA`; either is accepted.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.
- ``CHECKSUM``: the check digit or check letter does not match the rest of the number, which usually
  means a typing mistake.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_peru_documento_nacional_de_identidad import (
        PeruDocumentoNacionalDeIdentidad,
        validate,
    )

    validate("10117410-2")  # None
    number = PeruDocumentoNacionalDeIdentidad.parse("10117410-2")
    number.value  # "101174102"

This package is the Python twin of the Rust crate peru-documento-nacional-de-identidad: same rules,
same error kinds, same worked examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "PeruDocumentoNacionalDeIdentidad",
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
    Raised by :meth:`PeruDocumentoNacionalDeIdentidad.parse` for a value that :func:`validate`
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
    Validate a National Identity Document (DNI) (Peru). The value is first reduced to its compact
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

    :func:`validate` calls this first, and :class:`PeruDocumentoNacionalDeIdentidad` stores its
    result. It never fails on a string: validation, not normalization, decides whether a value is
    acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class PeruDocumentoNacionalDeIdentidad:
    """
    A National Identity Document (DNI) (Peru) that has passed validate, held in its compact form.

    Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
    sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
    of `KJIHGFEDCBA`; either is accepted.

    Constructing one validates first (``PeruDocumentoNacionalDeIdentidad(value)`` and :meth:`parse`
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
    def parse(cls, value: str) -> PeruDocumentoNacionalDeIdentidad:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> PeruDocumentoNacionalDeIdentidad | None:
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
        return f"PeruDocumentoNacionalDeIdentidad({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, PeruDocumentoNacionalDeIdentidad):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, PeruDocumentoNacionalDeIdentidad):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("PeruDocumentoNacionalDeIdentidad is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("PeruDocumentoNacionalDeIdentidad is immutable")

    def __reduce__(self) -> tuple[type[PeruDocumentoNacionalDeIdentidad], tuple[str]]:
        return (PeruDocumentoNacionalDeIdentidad, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (the check character can be a letter).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Eight digits alone, or eight digits plus the check character.
    if len(s) != 8 and len(s) != 9:
        return ErrorKind.LENGTH
    # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    # Characters because the number part allows only digits.
    if not _is_digits(s[:8]):
        return ErrorKind.CHARACTERS
    # Without the optional check character there is nothing more to verify.
    if len(s) == 8:
        return None
    # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    # the two equivalent check tables below.
    r = _weighted_sum(_digits_of(s[:8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
    check = s[8]
    # The check may be printed as a digit (table 65432110987) or as a letter (table
    # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if "65432110987"[r] == check or "KJIHGFEDCBA"[r] == check:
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
