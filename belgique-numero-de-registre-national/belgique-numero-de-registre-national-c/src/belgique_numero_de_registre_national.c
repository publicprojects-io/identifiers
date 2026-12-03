/*
 * belgique_numero_de_registre_national.c: the National Register Number (NRN) (Belgium) validator.
 *
 * The C twin of the Rust crate belgique-numero-de-registre-national; the public API is documented
 * in include/belgique_numero_de_registre_national.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * belgique_numero_de_registre_national_ functions declared in the header.
 */
#include "belgique_numero_de_registre_national.h"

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
 * Length); BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK when both hold. */
static belgique_numero_de_registre_national_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK;
        }
    }
    return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH;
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
 * BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
static uint64_t expected(uint64_t value) {
    return 97 - (value % 97);
}
static belgique_numero_de_registre_national_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    belgique_numero_de_registre_national_result r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK) {
        return r;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    uint32_t month = field(s + 2, 2);
    uint32_t day = field(s + 4, 2);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52)) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (field(s + 6, 3) == 0) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    uint64_t check = number(s + 9, n - 9);
    uint64_t base = number(s, 9);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == expected(base) || check == expected(2000000000u + base)) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK;
    }
    return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate(const char *value) {
    if (value == NULL) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS;
    }
    return belgique_numero_de_registre_national_validate_n(value, strlen(value));
}

belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH;
    }
    belgique_numero_de_registre_national_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool belgique_numero_de_registre_national_is_valid(const char *value) {
    return belgique_numero_de_registre_national_validate(value) == BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK;
}

bool belgique_numero_de_registre_national_is_valid_n(const char *value, size_t length) {
    return belgique_numero_de_registre_national_validate_n(value, length) == BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK;
}

size_t belgique_numero_de_registre_national_compact(const char *value, char *out, size_t out_size) {
    return belgique_numero_de_registre_national_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t belgique_numero_de_registre_national_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

belgique_numero_de_registre_national_result belgique_numero_de_registre_national_parse(const char *value, belgique_numero_de_registre_national_value *out) {
    if (out == NULL) {
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    belgique_numero_de_registre_national_result result = belgique_numero_de_registre_national_validate(value);
    if (result != BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK) {
        return result;
    }
    if (belgique_numero_de_registre_national_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH;
    }
    return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK;
}

const char *belgique_numero_de_registre_national_describe(belgique_numero_de_registre_national_result result) {
    switch (result) {
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK:
        return "valid";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH:
        return "the wrong number of characters";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE:
        return "an embedded date that is not a real calendar date";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
