/*
 * norge_fodselsnummer.c: the Birth Number / 11-digit Personal ID (Norway) validator.
 *
 * The C twin of the Rust crate norge-fodselsnummer; the public API is documented in
 * include/norge_fodselsnummer.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * norge_fodselsnummer_ functions declared in the header.
 */
#include "norge_fodselsnummer.h"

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
 * Length); NORGE_FODSELSNUMMER_OK when both hold. */
static norge_fodselsnummer_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return NORGE_FODSELSNUMMER_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return NORGE_FODSELSNUMMER_OK;
        }
    }
    return NORGE_FODSELSNUMMER_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or NORGE_FODSELSNUMMER_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
// written as 0. A result of 10 is kept as 10 so it can be rejected below.
static uint32_t modulus11(const uint32_t *d, const uint32_t *weights, size_t count) {
    uint32_t k = 11 - weighted_sum(d, 11, weights, count) % 11;
    return k == 11 ? 0 : k;
}
static norge_fodselsnummer_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    norge_fodselsnummer_result r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != NORGE_FODSELSNUMMER_OK) {
        return r;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    uint32_t d[11];
    digits_of(s, n, d);
    // Positions 1-2 are the day and 3-4 the month of birth.
    uint32_t day = field(s, 2);
    uint32_t month = field(s + 2, 2);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    uint32_t yy = field(s + 4, 2);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    uint32_t serial = field(s + 6, 3);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    uint32_t century;
    if (serial < 500) {
        century = 1900;
    } else if (serial < 750 && yy >= 54) {
        century = 1800;
    } else if (serial >= 900 && yy >= 40) {
        century = 1900;
    } else if (yy < 40) {
        century = 2000;
    } else {
        return NORGE_FODSELSNUMMER_DATE;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!is_calendar_date(century + yy, month, day)) {
        return NORGE_FODSELSNUMMER_DATE;
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    uint32_t k1 = modulus11(d, (const uint32_t[]){3, 7, 6, 1, 8, 9, 4, 5, 2}, 9);
    // The second check digit (position 11) covers those nine plus the first check digit.
    uint32_t k2 = modulus11(d, (const uint32_t[]){5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 10);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
        return NORGE_FODSELSNUMMER_OK;
    }
    return NORGE_FODSELSNUMMER_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

norge_fodselsnummer_result norge_fodselsnummer_validate(const char *value) {
    if (value == NULL) {
        return NORGE_FODSELSNUMMER_CHARACTERS;
    }
    return norge_fodselsnummer_validate_n(value, strlen(value));
}

norge_fodselsnummer_result norge_fodselsnummer_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return NORGE_FODSELSNUMMER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return NORGE_FODSELSNUMMER_LENGTH;
    }
    norge_fodselsnummer_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool norge_fodselsnummer_is_valid(const char *value) {
    return norge_fodselsnummer_validate(value) == NORGE_FODSELSNUMMER_OK;
}

bool norge_fodselsnummer_is_valid_n(const char *value, size_t length) {
    return norge_fodselsnummer_validate_n(value, length) == NORGE_FODSELSNUMMER_OK;
}

size_t norge_fodselsnummer_compact(const char *value, char *out, size_t out_size) {
    return norge_fodselsnummer_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t norge_fodselsnummer_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

norge_fodselsnummer_result norge_fodselsnummer_parse(const char *value, norge_fodselsnummer_value *out) {
    if (out == NULL) {
        return NORGE_FODSELSNUMMER_CHARACTERS;
    }
    out->compact[0] = '\0';
    norge_fodselsnummer_result result = norge_fodselsnummer_validate(value);
    if (result != NORGE_FODSELSNUMMER_OK) {
        return result;
    }
    if (norge_fodselsnummer_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return NORGE_FODSELSNUMMER_LENGTH;
    }
    return NORGE_FODSELSNUMMER_OK;
}

const char *norge_fodselsnummer_describe(norge_fodselsnummer_result result) {
    switch (result) {
    case NORGE_FODSELSNUMMER_OK:
        return "valid";
    case NORGE_FODSELSNUMMER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case NORGE_FODSELSNUMMER_LENGTH:
        return "the wrong number of characters";
    case NORGE_FODSELSNUMMER_CHECKSUM:
        return "the check digit or check letter does not match";
    case NORGE_FODSELSNUMMER_DATE:
        return "an embedded date that is not a real calendar date";
    case NORGE_FODSELSNUMMER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
