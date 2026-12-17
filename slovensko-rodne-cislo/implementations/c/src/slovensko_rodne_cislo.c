/*
 * slovensko_rodne_cislo.c: the Birth Number / Personal Number (Slovakia) validator.
 *
 * The C twin of the Rust crate slovensko-rodne-cislo; the public API is documented in
 * include/slovensko_rodne_cislo.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * slovensko_rodne_cislo_ functions declared in the header.
 */
#include "slovensko_rodne_cislo.h"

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
 * Length); SLOVENSKO_RODNE_CISLO_OK when both hold. */
static slovensko_rodne_cislo_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SLOVENSKO_RODNE_CISLO_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SLOVENSKO_RODNE_CISLO_OK;
        }
    }
    return SLOVENSKO_RODNE_CISLO_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or SLOVENSKO_RODNE_CISLO_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static slovensko_rodne_cislo_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    slovensko_rodne_cislo_result r = check_digits(s, n, (const size_t[]){9, 10}, 2);
    if (r != SLOVENSKO_RODNE_CISLO_OK) {
        return r;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    uint32_t yy = field(s, 2);
    uint32_t month = field(s + 2, 2);
    uint32_t day = field(s + 4, 2);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (n == 9 && yy >= 54) {
        return SLOVENSKO_RODNE_CISLO_STRUCTURE;
    }
    // Women have 50 added to the month; remove it.
    if (month > 50) {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    uint32_t year = n == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!is_calendar_date(year, month, day)) {
        return SLOVENSKO_RODNE_CISLO_DATE;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (n == 9) {
        return SLOVENSKO_RODNE_CISLO_OK;
    }
    // Positions 1-9 and the check digit in position 10.
    uint64_t first9 = number(s, 9);
    uint64_t check = number(s + 9, n - 9);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (number(s, n) % 11 == 0 || (first9 % 11 == 10 && check == 0)) {
        return SLOVENSKO_RODNE_CISLO_OK;
    }
    return SLOVENSKO_RODNE_CISLO_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

slovensko_rodne_cislo_result slovensko_rodne_cislo_validate(const char *value) {
    if (value == NULL) {
        return SLOVENSKO_RODNE_CISLO_CHARACTERS;
    }
    return slovensko_rodne_cislo_validate_n(value, strlen(value));
}

slovensko_rodne_cislo_result slovensko_rodne_cislo_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SLOVENSKO_RODNE_CISLO_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SLOVENSKO_RODNE_CISLO_LENGTH;
    }
    slovensko_rodne_cislo_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool slovensko_rodne_cislo_is_valid(const char *value) {
    return slovensko_rodne_cislo_validate(value) == SLOVENSKO_RODNE_CISLO_OK;
}

bool slovensko_rodne_cislo_is_valid_n(const char *value, size_t length) {
    return slovensko_rodne_cislo_validate_n(value, length) == SLOVENSKO_RODNE_CISLO_OK;
}

size_t slovensko_rodne_cislo_compact(const char *value, char *out, size_t out_size) {
    return slovensko_rodne_cislo_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t slovensko_rodne_cislo_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

slovensko_rodne_cislo_result slovensko_rodne_cislo_parse(const char *value, slovensko_rodne_cislo_value *out) {
    if (out == NULL) {
        return SLOVENSKO_RODNE_CISLO_CHARACTERS;
    }
    out->compact[0] = '\0';
    slovensko_rodne_cislo_result result = slovensko_rodne_cislo_validate(value);
    if (result != SLOVENSKO_RODNE_CISLO_OK) {
        return result;
    }
    if (slovensko_rodne_cislo_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SLOVENSKO_RODNE_CISLO_LENGTH;
    }
    return SLOVENSKO_RODNE_CISLO_OK;
}

const char *slovensko_rodne_cislo_describe(slovensko_rodne_cislo_result result) {
    switch (result) {
    case SLOVENSKO_RODNE_CISLO_OK:
        return "valid";
    case SLOVENSKO_RODNE_CISLO_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SLOVENSKO_RODNE_CISLO_LENGTH:
        return "the wrong number of characters";
    case SLOVENSKO_RODNE_CISLO_CHECKSUM:
        return "the check digit or check letter does not match";
    case SLOVENSKO_RODNE_CISLO_DATE:
        return "an embedded date that is not a real calendar date";
    case SLOVENSKO_RODNE_CISLO_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
