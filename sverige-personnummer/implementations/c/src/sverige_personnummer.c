/*
 * sverige_personnummer.c: the Personal Identity Number (Sweden) validator.
 *
 * The C twin of the Rust crate sverige-personnummer; the public API is documented in
 * include/sverige_personnummer.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * sverige_personnummer_ functions declared in the header.
 */
#include "sverige_personnummer.h"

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
 * Length); SVERIGE_PERSONNUMMER_OK when both hold. */
static sverige_personnummer_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SVERIGE_PERSONNUMMER_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SVERIGE_PERSONNUMMER_OK;
        }
    }
    return SVERIGE_PERSONNUMMER_LENGTH;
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

/* True when digits (n bytes, check digit last) passes the Luhn check (ISO/IEC 7812-1). */
static bool luhn_valid(const char *digits, size_t n) {
    if (!is_digits(digits, n)) {
        return false;
    }
    uint32_t sum = 0;
    for (size_t i = 0; i < n; i++) {
        uint32_t d = (uint32_t)(digits[n - 1 - i] - '0');
        if (i % 2 == 1) {
            d *= 2;
            if (d > 9) {
                d -= 9;
            }
        }
        sum += d;
    }
    return sum % 10 == 0;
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
 * scheme's rules in order, returning the first rule broken, or SVERIGE_PERSONNUMMER_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static sverige_personnummer_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), ten or twelve of them (else Length).
    sverige_personnummer_result r = check_digits(s, n, (const size_t[]){10, 12}, 2);
    if (r != SVERIGE_PERSONNUMMER_OK) {
        return r;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const char *ten = n == 12 ? s + 2 : s;
    size_t tn = n == 12 ? n - 2 : n;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    uint32_t mm = field(ten + 2, 2);
    uint32_t dd = field(ten + 4, 2);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    bool date_ok = n == 12 ? is_calendar_date(field(s, 4), mm, dd)
                           : (mm >= 1 && mm <= 12) && (dd >= 1 && dd <= 31);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return SVERIGE_PERSONNUMMER_DATE;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return luhn_valid(ten, tn) ? SVERIGE_PERSONNUMMER_OK : SVERIGE_PERSONNUMMER_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/' && c != '+') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

sverige_personnummer_result sverige_personnummer_validate(const char *value) {
    if (value == NULL) {
        return SVERIGE_PERSONNUMMER_CHARACTERS;
    }
    return sverige_personnummer_validate_n(value, strlen(value));
}

sverige_personnummer_result sverige_personnummer_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SVERIGE_PERSONNUMMER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SVERIGE_PERSONNUMMER_LENGTH;
    }
    sverige_personnummer_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool sverige_personnummer_is_valid(const char *value) {
    return sverige_personnummer_validate(value) == SVERIGE_PERSONNUMMER_OK;
}

bool sverige_personnummer_is_valid_n(const char *value, size_t length) {
    return sverige_personnummer_validate_n(value, length) == SVERIGE_PERSONNUMMER_OK;
}

size_t sverige_personnummer_compact(const char *value, char *out, size_t out_size) {
    return sverige_personnummer_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t sverige_personnummer_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

sverige_personnummer_result sverige_personnummer_parse(const char *value, sverige_personnummer_value *out) {
    if (out == NULL) {
        return SVERIGE_PERSONNUMMER_CHARACTERS;
    }
    out->compact[0] = '\0';
    sverige_personnummer_result result = sverige_personnummer_validate(value);
    if (result != SVERIGE_PERSONNUMMER_OK) {
        return result;
    }
    if (sverige_personnummer_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SVERIGE_PERSONNUMMER_LENGTH;
    }
    return SVERIGE_PERSONNUMMER_OK;
}

const char *sverige_personnummer_describe(sverige_personnummer_result result) {
    switch (result) {
    case SVERIGE_PERSONNUMMER_OK:
        return "valid";
    case SVERIGE_PERSONNUMMER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SVERIGE_PERSONNUMMER_LENGTH:
        return "the wrong number of characters";
    case SVERIGE_PERSONNUMMER_CHECKSUM:
        return "the check digit or check letter does not match";
    case SVERIGE_PERSONNUMMER_DATE:
        return "an embedded date that is not a real calendar date";
    case SVERIGE_PERSONNUMMER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
