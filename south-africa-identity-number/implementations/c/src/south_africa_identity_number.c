/*
 * south_africa_identity_number.c: the South African Identity Number (South Africa) validator.
 *
 * The C twin of the Rust crate south-africa-identity-number; the public API is documented in
 * include/south_africa_identity_number.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * south_africa_identity_number_ functions declared in the header.
 */
#include "south_africa_identity_number.h"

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
 * Length); SOUTH_AFRICA_IDENTITY_NUMBER_OK when both hold. */
static south_africa_identity_number_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SOUTH_AFRICA_IDENTITY_NUMBER_OK;
        }
    }
    return SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or SOUTH_AFRICA_IDENTITY_NUMBER_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static south_africa_identity_number_result validate_compact(const char *s, size_t n) {
    // A South African ID number is thirteen digits.
    south_africa_identity_number_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != SOUTH_AFRICA_IDENTITY_NUMBER_OK) {
        return r;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!is_month_day(field(s + 2, 2), field(s + 4, 2))) {
        return SOUTH_AFRICA_IDENTITY_NUMBER_DATE;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? SOUTH_AFRICA_IDENTITY_NUMBER_OK : SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

south_africa_identity_number_result south_africa_identity_number_validate(const char *value) {
    if (value == NULL) {
        return SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS;
    }
    return south_africa_identity_number_validate_n(value, strlen(value));
}

south_africa_identity_number_result south_africa_identity_number_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH;
    }
    south_africa_identity_number_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool south_africa_identity_number_is_valid(const char *value) {
    return south_africa_identity_number_validate(value) == SOUTH_AFRICA_IDENTITY_NUMBER_OK;
}

bool south_africa_identity_number_is_valid_n(const char *value, size_t length) {
    return south_africa_identity_number_validate_n(value, length) == SOUTH_AFRICA_IDENTITY_NUMBER_OK;
}

size_t south_africa_identity_number_compact(const char *value, char *out, size_t out_size) {
    return south_africa_identity_number_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t south_africa_identity_number_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

south_africa_identity_number_result south_africa_identity_number_parse(const char *value, south_africa_identity_number_value *out) {
    if (out == NULL) {
        return SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS;
    }
    out->compact[0] = '\0';
    south_africa_identity_number_result result = south_africa_identity_number_validate(value);
    if (result != SOUTH_AFRICA_IDENTITY_NUMBER_OK) {
        return result;
    }
    if (south_africa_identity_number_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH;
    }
    return SOUTH_AFRICA_IDENTITY_NUMBER_OK;
}

const char *south_africa_identity_number_describe(south_africa_identity_number_result result) {
    switch (result) {
    case SOUTH_AFRICA_IDENTITY_NUMBER_OK:
        return "valid";
    case SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH:
        return "the wrong number of characters";
    case SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM:
        return "the check digit or check letter does not match";
    case SOUTH_AFRICA_IDENTITY_NUMBER_DATE:
        return "an embedded date that is not a real calendar date";
    case SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
