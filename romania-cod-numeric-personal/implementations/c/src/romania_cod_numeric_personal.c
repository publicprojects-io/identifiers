/*
 * romania_cod_numeric_personal.c: the Personal Numerical Code (CNP) (Romania) validator.
 *
 * The C twin of the Rust crate romania-cod-numeric-personal; the public API is documented in
 * include/romania_cod_numeric_personal.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * romania_cod_numeric_personal_ functions declared in the header.
 */
#include "romania_cod_numeric_personal.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER 256

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

/* The identifier (length bytes) with its separators (space, dot, dash, slash) removed; nothing
 * else is touched. Writes what fits into out (see emit) and returns the full length. */
static size_t strip_separators(const char *value, size_t length, char *out, size_t out_size) {
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

/* True when s (n bytes) is non-empty and every byte is an ASCII digit. */
static bool is_digits(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i])) {
            return false;
        }
    }
    return true;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); ROMANIA_COD_NUMERIC_PERSONAL_OK when both hold. */
static romania_cod_numeric_personal_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return ROMANIA_COD_NUMERIC_PERSONAL_OK;
        }
    }
    return ROMANIA_COD_NUMERIC_PERSONAL_LENGTH;
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
}

/* The decimal value of an all-digit string s (n bytes); long input saturates. */
static uint64_t number(const char *s, size_t n) {
    uint64_t value = 0;
    for (size_t i = 0; i < n; i++) {
        uint64_t d = (uint64_t)(unsigned char)((unsigned char)s[i] - '0');
        if (value > (UINT64_MAX - d) / 10) {
            value = UINT64_MAX;
        } else {
            value = value * 10 + d;
        }
    }
    return value;
}

/* The decimal value of a short all-digit field (a day, a month, a year); saturates at
 * UINT32_MAX. */
static uint32_t field(const char *s, size_t n) {
    uint64_t value = number(s, n);
    return value > UINT32_MAX ? UINT32_MAX : (uint32_t)value;
}

/* The sum of each digit times its weight, over as many digits as both arrays have (nd digits,
 * nw weights). Unsigned 32-bit arithmetic, as Rust's u32. */
static uint32_t weighted_sum(const uint32_t *d, size_t nd, const uint32_t *w, size_t nw) {
    uint32_t sum = 0;
    for (size_t i = 0; i < nd && i < nw; i++) {
        sum += d[i] * w[i];
    }
    return sum;
}

/* True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
static bool is_calendar_date(uint32_t year, uint32_t month, uint32_t day) {
    bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    uint32_t last;
    switch (month) {
    case 1: case 3: case 5: case 7: case 8: case 10: case 12:
        last = 31;
        break;
    case 4: case 6: case 9: case 11:
        last = 30;
        break;
    case 2:
        last = leap ? 29 : 28;
        break;
    default:
        return false;
    }
    return day >= 1 && day <= last;
}

/* True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known. */
static bool is_month_day(uint32_t month, uint32_t day) {
    return is_calendar_date(2000, month, day);
}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {
        buf[n] = '\0';
        return buf;
    }
    char *heap = malloc(n + 1);
    if (heap == NULL) {
        return NULL;
    }
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\0';
    return heap;
}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or ROMANIA_COD_NUMERIC_PERSONAL_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static romania_cod_numeric_personal_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    romania_cod_numeric_personal_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != ROMANIA_COD_NUMERIC_PERSONAL_OK) {
        return r;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) {
        return ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    uint32_t county = field(s + 7, 2);
    if (!((county >= 1 && county <= 46) || county == 51 || county == 52)) {
        return ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    uint32_t month = field(s + 3, 2);
    uint32_t day = field(s + 5, 2);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    uint32_t century = 0;
    switch (d[0]) {
    case 1: case 2: century = 1900; break;
    case 3: case 4: century = 1800; break;
    case 5: case 6: century = 2000; break;
    default: century = 0; break;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    bool date_ok = century != 0 ? is_calendar_date(century + field(s + 1, 2), month, day)
                                : is_month_day(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return ROMANIA_COD_NUMERIC_PERSONAL_DATE;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    uint32_t remainder = weighted_sum(d, 13, (const uint32_t[]){2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}, 12) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? ROMANIA_COD_NUMERIC_PERSONAL_OK : ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

romania_cod_numeric_personal_result romania_cod_numeric_personal_validate(const char *value) {
    if (value == NULL) {
        return ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS;
    }
    return romania_cod_numeric_personal_validate_n(value, strlen(value));
}

romania_cod_numeric_personal_result romania_cod_numeric_personal_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ROMANIA_COD_NUMERIC_PERSONAL_LENGTH;
    }
    romania_cod_numeric_personal_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool romania_cod_numeric_personal_is_valid(const char *value) {
    return romania_cod_numeric_personal_validate(value) == ROMANIA_COD_NUMERIC_PERSONAL_OK;
}

bool romania_cod_numeric_personal_is_valid_n(const char *value, size_t length) {
    return romania_cod_numeric_personal_validate_n(value, length) == ROMANIA_COD_NUMERIC_PERSONAL_OK;
}

size_t romania_cod_numeric_personal_compact(const char *value, char *out, size_t out_size) {
    return romania_cod_numeric_personal_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t romania_cod_numeric_personal_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

romania_cod_numeric_personal_result romania_cod_numeric_personal_parse(const char *value, romania_cod_numeric_personal_value *out) {
    if (out == NULL) {
        return ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    romania_cod_numeric_personal_result result = romania_cod_numeric_personal_validate(value);
    if (result != ROMANIA_COD_NUMERIC_PERSONAL_OK) {
        return result;
    }
    if (romania_cod_numeric_personal_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ROMANIA_COD_NUMERIC_PERSONAL_LENGTH;
    }
    return ROMANIA_COD_NUMERIC_PERSONAL_OK;
}

const char *romania_cod_numeric_personal_describe(romania_cod_numeric_personal_result result) {
    switch (result) {
    case ROMANIA_COD_NUMERIC_PERSONAL_OK:
        return "valid";
    case ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ROMANIA_COD_NUMERIC_PERSONAL_LENGTH:
        return "the wrong number of characters";
    case ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case ROMANIA_COD_NUMERIC_PERSONAL_DATE:
        return "an embedded date that is not a real calendar date";
    case ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
