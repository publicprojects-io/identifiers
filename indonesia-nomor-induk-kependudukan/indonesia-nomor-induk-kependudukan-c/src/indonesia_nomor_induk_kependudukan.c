/*
 * indonesia_nomor_induk_kependudukan.c: the Population Identification Number (NIK) (Indonesia)
 * validator.
 *
 * The C twin of the Rust crate indonesia-nomor-induk-kependudukan; the public API is documented in
 * include/indonesia_nomor_induk_kependudukan.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * indonesia_nomor_induk_kependudukan_ functions declared in the header.
 */
#include "indonesia_nomor_induk_kependudukan.h"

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

/* True when s (n bytes) begins with the NUL-terminated prefix (Rust's s.starts_with(prefix)). */
static bool starts_with(const char *s, size_t n, const char *prefix) {
    size_t i = 0;
    for (; prefix[i] != '\0'; i++) {
        if (i >= n || s[i] != prefix[i]) {
            return false;
        }
    }
    return true;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK when both hold. */
static indonesia_nomor_induk_kependudukan_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK;
        }
    }
    return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or
 * INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static indonesia_nomor_induk_kependudukan_result validate_compact(const char *s, size_t n) {
    // A NIK is sixteen digits.
    indonesia_nomor_induk_kependudukan_result r = check_digits(s, n, (const size_t[]){16}, 1);
    if (r != INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK) {
        return r;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (starts_with(s, n, "00")) {
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    uint32_t day = field(s + 6, 2);
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return is_month_day(field(s + 8, 2), day) ? INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK : INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate(const char *value) {
    if (value == NULL) {
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS;
    }
    return indonesia_nomor_induk_kependudukan_validate_n(value, strlen(value));
}

indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH;
    }
    indonesia_nomor_induk_kependudukan_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool indonesia_nomor_induk_kependudukan_is_valid(const char *value) {
    return indonesia_nomor_induk_kependudukan_validate(value) == INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK;
}

bool indonesia_nomor_induk_kependudukan_is_valid_n(const char *value, size_t length) {
    return indonesia_nomor_induk_kependudukan_validate_n(value, length) == INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK;
}

size_t indonesia_nomor_induk_kependudukan_compact(const char *value, char *out, size_t out_size) {
    return indonesia_nomor_induk_kependudukan_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t indonesia_nomor_induk_kependudukan_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_parse(const char *value, indonesia_nomor_induk_kependudukan_value *out) {
    if (out == NULL) {
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS;
    }
    out->compact[0] = '\0';
    indonesia_nomor_induk_kependudukan_result result = indonesia_nomor_induk_kependudukan_validate(value);
    if (result != INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK) {
        return result;
    }
    if (indonesia_nomor_induk_kependudukan_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH;
    }
    return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK;
}

const char *indonesia_nomor_induk_kependudukan_describe(indonesia_nomor_induk_kependudukan_result result) {
    switch (result) {
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK:
        return "valid";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH:
        return "the wrong number of characters";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHECKSUM:
        return "the check digit or check letter does not match";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE:
        return "an embedded date that is not a real calendar date";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
