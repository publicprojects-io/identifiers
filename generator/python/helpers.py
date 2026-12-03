# Private helper snippets for the Python packages, the Python twins of ../helpers.rs,
# ../ts/helpers.ts and ../java/helpers.java. The generator copies into each package only the
# snippets its validator uses (and their dependencies), as private module-level functions, so
# every package is self-contained and shares no code.
# Format: "# ---- name: dep dep ..." then the snippet.
#
# Every helper gives the same result as its Rust twin for every input, including non-ASCII
# input: the character tests below match ASCII only (explicit ranges, never str.isdigit or
# str.isalpha, which accept other scripts), as the Rust byte tests do. A Python str indexes
# code points, so a validator that has already checked for ASCII can use len(s) where Rust uses
# s.len().

# ---- _strip_separators:
def _strip_separators(value: str) -> str:
    """The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    touched."""
    return "".join(c for c in value if c not in " .-/")


# ---- _is_digits:
def _is_digits(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit."""
    return s != "" and all("0" <= c <= "9" for c in s)


# ---- _is_upper:
def _is_upper(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII upper-case letter."""
    return s != "" and all("A" <= c <= "Z" for c in s)


# ---- _is_upper_alnum:
def _is_upper_alnum(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit or upper-case
    letter."""
    return s != "" and all("0" <= c <= "9" or "A" <= c <= "Z" for c in s)


# ---- _check_digits: _is_digits
def _check_digits(s: str, *lengths: int) -> ErrorKind | None:
    """Every character a digit (else ``CHARACTERS``), and one of the allowed lengths (else
    ``LENGTH``); None when both hold."""
    if not _is_digits(s):
        return ErrorKind.CHARACTERS
    if len(s) not in lengths:
        return ErrorKind.LENGTH
    return None


# ---- _digits_of:
def _digits_of(s: str) -> list[int]:
    """The value of each character of an all-digit string."""
    return [ord(c) - 48 for c in s]


# ---- _number:
def _number(s: str) -> int:
    """The decimal value of an all-digit string; a value too large for a Rust u64 saturates,
    as the Rust twin's does."""
    n = 0
    for c in s:
        n = min(n * 10 + (ord(c) - 48), 18446744073709551615)
    return n


# ---- _field: _number
def _field(s: str) -> int:
    """The decimal value of a short all-digit field (a day, a month, a year); saturates at the
    largest Rust u32, as the Rust twin's does."""
    return min(_number(s), 4294967295)


# ---- _weighted_sum:
def _weighted_sum(digits: list[int], weights: list[int]) -> int:
    """The sum of each digit times its weight, over as many digits as both lists have."""
    return sum(d * w for d, w in zip(digits, weights, strict=False))


# ---- _modulo:
def _modulo(digits: str, n: int) -> int:
    """``digits`` (an all-digit string) modulo ``n``, digit by digit, as the Rust twin
    computes it."""
    r = 0
    for c in digits:
        r = (r * 10 + (ord(c) - 48)) % n
    return r


# ---- _luhn_valid: _is_digits
def _luhn_valid(digits: str) -> bool:
    """True when ``digits`` (check digit last) passes the Luhn check (ISO/IEC 7812-1)."""
    if not _is_digits(digits):
        return False
    total = 0
    for i, c in enumerate(reversed(digits)):
        d = ord(c) - 48
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0


# ---- _verhoeff_valid: _is_digits
def _verhoeff_valid(digits: str) -> bool:
    """True when ``digits`` (check digit last) passes the Verhoeff check."""
    d = (
        (0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
        (1, 2, 3, 4, 0, 6, 7, 8, 9, 5),
        (2, 3, 4, 0, 1, 7, 8, 9, 5, 6),
        (3, 4, 0, 1, 2, 8, 9, 5, 6, 7),
        (4, 0, 1, 2, 3, 9, 5, 6, 7, 8),
        (5, 9, 8, 7, 6, 0, 4, 3, 2, 1),
        (6, 5, 9, 8, 7, 1, 0, 4, 3, 2),
        (7, 6, 5, 9, 8, 2, 1, 0, 4, 3),
        (8, 7, 6, 5, 9, 3, 2, 1, 0, 4),
        (9, 8, 7, 6, 5, 4, 3, 2, 1, 0),
    )
    p = (
        (0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
        (1, 5, 7, 6, 2, 8, 3, 0, 9, 4),
        (5, 8, 0, 3, 7, 9, 6, 1, 4, 2),
        (8, 9, 1, 6, 0, 4, 3, 5, 2, 7),
        (9, 4, 5, 3, 1, 2, 6, 8, 7, 0),
        (4, 2, 8, 6, 5, 7, 3, 9, 0, 1),
        (2, 7, 9, 3, 8, 0, 6, 4, 1, 5),
        (7, 0, 4, 6, 9, 1, 3, 2, 5, 8),
    )
    if not _is_digits(digits):
        return False
    c = 0
    for i, ch in enumerate(reversed(digits)):
        c = d[c][p[i % 8][ord(ch) - 48]]
    return c == 0


# ---- _is_calendar_date:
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


# ---- _is_month_day: _is_calendar_date
def _is_month_day(month: int, day: int) -> bool:
    """True when month and day could be a real day in some year: February allows 29, because
    the century of a two-digit year is not always known."""
    return _is_calendar_date(2000, month, day)
