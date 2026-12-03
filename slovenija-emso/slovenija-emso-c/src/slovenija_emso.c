/*
 * slovenija_emso.c: the Unique Master Citizen Number (EMŠO) (Slovenia) validator.
 *
 * The C twin of the Rust crate slovenija-emso; the public API is documented in
 * include/slovenija_emso.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * slovenija_emso_ functions declared in the header.
 */
#include "slovenija_emso.h"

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
 * Length); SLOVENIJA_EMSO_OK when both hold. */
static slovenija_emso_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SLOVENIJA_EMSO_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SLOVENIJA_EMSO_OK;
        }
    }
    return SLOVENIJA_EMSO_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or SLOVENIJA_EMSO_OK when every rule
 * passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static slovenija_emso_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    slovenija_emso_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != SLOVENIJA_EMSO_OK) {
        return r;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // Positions 5-7 are the last three digits of the year of birth.
    uint32_t yyy = field(s + 4, 3);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    uint32_t year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!is_calendar_date(year, field(s + 2, 2), field(s, 2))) {
        return SLOVENIJA_EMSO_DATE;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    uint32_t check = 11 - weighted_sum(d, 13, (const uint32_t[]){7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 12) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check != 10 && check == d[12] ? SLOVENIJA_EMSO_OK : SLOVENIJA_EMSO_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

slovenija_emso_result slovenija_emso_validate(const char *value) {
    if (value == NULL) {
        return SLOVENIJA_EMSO_CHARACTERS;
    }
    return slovenija_emso_validate_n(value, strlen(value));
}

slovenija_emso_result slovenija_emso_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SLOVENIJA_EMSO_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SLOVENIJA_EMSO_LENGTH;
    }
    slovenija_emso_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool slovenija_emso_is_valid(const char *value) {
    return slovenija_emso_validate(value) == SLOVENIJA_EMSO_OK;
}

bool slovenija_emso_is_valid_n(const char *value, size_t length) {
    return slovenija_emso_validate_n(value, length) == SLOVENIJA_EMSO_OK;
}

size_t slovenija_emso_compact(const char *value, char *out, size_t out_size) {
    return slovenija_emso_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t slovenija_emso_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

slovenija_emso_result slovenija_emso_parse(const char *value, slovenija_emso_value *out) {
    if (out == NULL) {
        return SLOVENIJA_EMSO_CHARACTERS;
    }
    out->compact[0] = '\0';
    slovenija_emso_result result = slovenija_emso_validate(value);
    if (result != SLOVENIJA_EMSO_OK) {
        return result;
    }
    if (slovenija_emso_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SLOVENIJA_EMSO_LENGTH;
    }
    return SLOVENIJA_EMSO_OK;
}

const char *slovenija_emso_describe(slovenija_emso_result result) {
    switch (result) {
    case SLOVENIJA_EMSO_OK:
        return "valid";
    case SLOVENIJA_EMSO_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SLOVENIJA_EMSO_LENGTH:
        return "the wrong number of characters";
    case SLOVENIJA_EMSO_CHECKSUM:
        return "the check digit or check letter does not match";
    case SLOVENIJA_EMSO_DATE:
        return "an embedded date that is not a real calendar date";
    case SLOVENIJA_EMSO_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
