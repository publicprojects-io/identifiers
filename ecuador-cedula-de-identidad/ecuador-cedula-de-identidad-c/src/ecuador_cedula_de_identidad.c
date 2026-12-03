/*
 * ecuador_cedula_de_identidad.c: the Identity Card Number (Ecuador) validator.
 *
 * The C twin of the Rust crate ecuador-cedula-de-identidad; the public API is documented in
 * include/ecuador_cedula_de_identidad.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * ecuador_cedula_de_identidad_ functions declared in the header.
 */
#include "ecuador_cedula_de_identidad.h"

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
 * Length); ECUADOR_CEDULA_DE_IDENTIDAD_OK when both hold. */
static ecuador_cedula_de_identidad_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return ECUADOR_CEDULA_DE_IDENTIDAD_OK;
        }
    }
    return ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or ECUADOR_CEDULA_DE_IDENTIDAD_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static ecuador_cedula_de_identidad_result validate_compact(const char *s, size_t n) {
    // A cédula is exactly ten digits.
    ecuador_cedula_de_identidad_result r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != ECUADOR_CEDULA_DE_IDENTIDAD_OK) {
        return r;
    }
    uint32_t d[10];
    digits_of(s, n, d);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    uint32_t province = field(s, 2);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5) {
        return ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    uint32_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        uint32_t product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? ECUADOR_CEDULA_DE_IDENTIDAD_OK : ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate(const char *value) {
    if (value == NULL) {
        return ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    return ecuador_cedula_de_identidad_validate_n(value, strlen(value));
}

ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH;
    }
    ecuador_cedula_de_identidad_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool ecuador_cedula_de_identidad_is_valid(const char *value) {
    return ecuador_cedula_de_identidad_validate(value) == ECUADOR_CEDULA_DE_IDENTIDAD_OK;
}

bool ecuador_cedula_de_identidad_is_valid_n(const char *value, size_t length) {
    return ecuador_cedula_de_identidad_validate_n(value, length) == ECUADOR_CEDULA_DE_IDENTIDAD_OK;
}

size_t ecuador_cedula_de_identidad_compact(const char *value, char *out, size_t out_size) {
    return ecuador_cedula_de_identidad_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t ecuador_cedula_de_identidad_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_parse(const char *value, ecuador_cedula_de_identidad_value *out) {
    if (out == NULL) {
        return ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    out->compact[0] = '\0';
    ecuador_cedula_de_identidad_result result = ecuador_cedula_de_identidad_validate(value);
    if (result != ECUADOR_CEDULA_DE_IDENTIDAD_OK) {
        return result;
    }
    if (ecuador_cedula_de_identidad_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH;
    }
    return ECUADOR_CEDULA_DE_IDENTIDAD_OK;
}

const char *ecuador_cedula_de_identidad_describe(ecuador_cedula_de_identidad_result result) {
    switch (result) {
    case ECUADOR_CEDULA_DE_IDENTIDAD_OK:
        return "valid";
    case ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH:
        return "the wrong number of characters";
    case ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM:
        return "the check digit or check letter does not match";
    case ECUADOR_CEDULA_DE_IDENTIDAD_DATE:
        return "an embedded date that is not a real calendar date";
    case ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
