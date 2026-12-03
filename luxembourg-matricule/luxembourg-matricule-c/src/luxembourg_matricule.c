/*
 * luxembourg_matricule.c: the National Identification Number (Matricule) (Luxembourg) validator.
 *
 * The C twin of the Rust crate luxembourg-matricule; the public API is documented in
 * include/luxembourg_matricule.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * luxembourg_matricule_ functions declared in the header.
 */
#include "luxembourg_matricule.h"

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
 * Length); LUXEMBOURG_MATRICULE_OK when both hold. */
static luxembourg_matricule_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return LUXEMBOURG_MATRICULE_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return LUXEMBOURG_MATRICULE_OK;
        }
    }
    return LUXEMBOURG_MATRICULE_LENGTH;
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

/* True when digits (n bytes, check digit last) passes the Verhoeff check. */
static bool verhoeff_valid(const char *digits, size_t n) {
    static const unsigned char D[10][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
        {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
        {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
        {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
        {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
        {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
        {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
        {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
        {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
    };
    static const unsigned char P[8][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
        {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
        {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
        {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
        {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
        {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
        {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
    };
    if (!is_digits(digits, n)) {
        return false;
    }
    unsigned c = 0;
    for (size_t i = 0; i < n; i++) {
        c = D[c][P[i % 8][digits[n - 1 - i] - '0']];
    }
    return c == 0;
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
 * scheme's rules in order, returning the first rule broken, or LUXEMBOURG_MATRICULE_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static luxembourg_matricule_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    luxembourg_matricule_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != LUXEMBOURG_MATRICULE_OK) {
        return r;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!is_calendar_date(field(s, 4), field(s + 4, 2), field(s + 6, 2))) {
        return LUXEMBOURG_MATRICULE_DATE;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    bool luhn = luhn_valid(s, 12);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    char twelve[12];
    memcpy(twelve, s, 11);
    twelve[11] = s[12];
    bool verhoeff = verhoeff_valid(twelve, 12);
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? LUXEMBOURG_MATRICULE_OK : LUXEMBOURG_MATRICULE_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

luxembourg_matricule_result luxembourg_matricule_validate(const char *value) {
    if (value == NULL) {
        return LUXEMBOURG_MATRICULE_CHARACTERS;
    }
    return luxembourg_matricule_validate_n(value, strlen(value));
}

luxembourg_matricule_result luxembourg_matricule_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return LUXEMBOURG_MATRICULE_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return LUXEMBOURG_MATRICULE_LENGTH;
    }
    luxembourg_matricule_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool luxembourg_matricule_is_valid(const char *value) {
    return luxembourg_matricule_validate(value) == LUXEMBOURG_MATRICULE_OK;
}

bool luxembourg_matricule_is_valid_n(const char *value, size_t length) {
    return luxembourg_matricule_validate_n(value, length) == LUXEMBOURG_MATRICULE_OK;
}

size_t luxembourg_matricule_compact(const char *value, char *out, size_t out_size) {
    return luxembourg_matricule_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t luxembourg_matricule_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

luxembourg_matricule_result luxembourg_matricule_parse(const char *value, luxembourg_matricule_value *out) {
    if (out == NULL) {
        return LUXEMBOURG_MATRICULE_CHARACTERS;
    }
    out->compact[0] = '\0';
    luxembourg_matricule_result result = luxembourg_matricule_validate(value);
    if (result != LUXEMBOURG_MATRICULE_OK) {
        return result;
    }
    if (luxembourg_matricule_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return LUXEMBOURG_MATRICULE_LENGTH;
    }
    return LUXEMBOURG_MATRICULE_OK;
}

const char *luxembourg_matricule_describe(luxembourg_matricule_result result) {
    switch (result) {
    case LUXEMBOURG_MATRICULE_OK:
        return "valid";
    case LUXEMBOURG_MATRICULE_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case LUXEMBOURG_MATRICULE_LENGTH:
        return "the wrong number of characters";
    case LUXEMBOURG_MATRICULE_CHECKSUM:
        return "the check digit or check letter does not match";
    case LUXEMBOURG_MATRICULE_DATE:
        return "an embedded date that is not a real calendar date";
    case LUXEMBOURG_MATRICULE_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
