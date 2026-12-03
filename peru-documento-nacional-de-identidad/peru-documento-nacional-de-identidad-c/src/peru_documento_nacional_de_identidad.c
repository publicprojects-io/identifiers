/*
 * peru_documento_nacional_de_identidad.c: the National Identity Document (DNI) (Peru) validator.
 *
 * The C twin of the Rust crate peru-documento-nacional-de-identidad; the public API is documented
 * in include/peru_documento_nacional_de_identidad.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * peru_documento_nacional_de_identidad_ functions declared in the header.
 */
#include "peru_documento_nacional_de_identidad.h"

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

/* True when byte c is an ASCII upper-case letter. */
static bool is_upper_letter(char c) {
    return c >= 'A' && c <= 'Z';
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

/* True when s (n bytes) is non-empty and every byte is an ASCII digit or upper-case letter. */
static bool is_upper_alnum(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i]) && !is_upper_letter(s[i])) {
            return false;
        }
    }
    return true;
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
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
 * PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static peru_documento_nacional_de_identidad_result validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!is_upper_alnum(s, n)) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (n != 8 && n != 9) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!is_digits(s, 8)) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS;
    }
    // Without the optional check character there is nothing more to verify.
    if (n == 8) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    uint32_t d[8];
    digits_of(s, 8, d);
    size_t r = (size_t)(weighted_sum(d, 8, (const uint32_t[]){3, 2, 7, 6, 5, 4, 3, 2}, 8) % 11);
    char check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987"[r] == check || "KJIHGFEDCBA"[r] == check) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK;
    }
    return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate(const char *value) {
    if (value == NULL) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS;
    }
    return peru_documento_nacional_de_identidad_validate_n(value, strlen(value));
}

peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH;
    }
    peru_documento_nacional_de_identidad_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool peru_documento_nacional_de_identidad_is_valid(const char *value) {
    return peru_documento_nacional_de_identidad_validate(value) == PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK;
}

bool peru_documento_nacional_de_identidad_is_valid_n(const char *value, size_t length) {
    return peru_documento_nacional_de_identidad_validate_n(value, length) == PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK;
}

size_t peru_documento_nacional_de_identidad_compact(const char *value, char *out, size_t out_size) {
    return peru_documento_nacional_de_identidad_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t peru_documento_nacional_de_identidad_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_parse(const char *value, peru_documento_nacional_de_identidad_value *out) {
    if (out == NULL) {
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS;
    }
    out->compact[0] = '\0';
    peru_documento_nacional_de_identidad_result result = peru_documento_nacional_de_identidad_validate(value);
    if (result != PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK) {
        return result;
    }
    if (peru_documento_nacional_de_identidad_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH;
    }
    return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK;
}

const char *peru_documento_nacional_de_identidad_describe(peru_documento_nacional_de_identidad_result result) {
    switch (result) {
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK:
        return "valid";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH:
        return "the wrong number of characters";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM:
        return "the check digit or check letter does not match";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_DATE:
        return "an embedded date that is not a real calendar date";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
