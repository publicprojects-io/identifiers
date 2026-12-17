/*
 * espana_codigo_de_identificacion_fiscal.c: the Tax Identification Number (Spain) validator.
 *
 * The C twin of the Rust crate espana-codigo-de-identificacion-fiscal; the public API is documented
 * in include/espana_codigo_de_identificacion_fiscal.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * espana_codigo_de_identificacion_fiscal_ functions declared in the header.
 */
#include "espana_codigo_de_identificacion_fiscal.h"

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
 * ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static espana_codigo_de_identificacion_fiscal_result validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (n != 9) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!is_digits(s, 8) || !is_upper_letter(s[8])) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    static const char table[] = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    size_t index = (size_t)(number(s, 8) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    return table[index] == s[8] ? ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK : ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate(const char *value) {
    if (value == NULL) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS;
    }
    return espana_codigo_de_identificacion_fiscal_validate_n(value, strlen(value));
}

espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH;
    }
    espana_codigo_de_identificacion_fiscal_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool espana_codigo_de_identificacion_fiscal_is_valid(const char *value) {
    return espana_codigo_de_identificacion_fiscal_validate(value) == ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK;
}

bool espana_codigo_de_identificacion_fiscal_is_valid_n(const char *value, size_t length) {
    return espana_codigo_de_identificacion_fiscal_validate_n(value, length) == ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK;
}

size_t espana_codigo_de_identificacion_fiscal_compact(const char *value, char *out, size_t out_size) {
    return espana_codigo_de_identificacion_fiscal_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t espana_codigo_de_identificacion_fiscal_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_parse(const char *value, espana_codigo_de_identificacion_fiscal_value *out) {
    if (out == NULL) {
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    espana_codigo_de_identificacion_fiscal_result result = espana_codigo_de_identificacion_fiscal_validate(value);
    if (result != ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK) {
        return result;
    }
    if (espana_codigo_de_identificacion_fiscal_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH;
    }
    return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK;
}

const char *espana_codigo_de_identificacion_fiscal_describe(espana_codigo_de_identificacion_fiscal_result result) {
    switch (result) {
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK:
        return "valid";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH:
        return "the wrong number of characters";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_DATE:
        return "an embedded date that is not a real calendar date";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
