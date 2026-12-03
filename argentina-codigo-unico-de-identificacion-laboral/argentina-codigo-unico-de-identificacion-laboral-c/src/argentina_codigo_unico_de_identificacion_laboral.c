/*
 * argentina_codigo_unico_de_identificacion_laboral.c: the Unique Labour Identification Code (CUIL)
 * (Argentina) validator.
 *
 * The C twin of the Rust crate argentina-codigo-unico-de-identificacion-laboral; the public API is
 * documented in include/argentina_codigo_unico_de_identificacion_laboral.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * argentina_codigo_unico_de_identificacion_laboral_ functions declared in the header.
 */
#include "argentina_codigo_unico_de_identificacion_laboral.h"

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

/* True when s (n bytes) is exactly the NUL-terminated text (Rust's s == "text"). */
static bool equals(const char *s, size_t n, const char *text) {
    size_t i = 0;
    for (; text[i] != '\0'; i++) {
        if (i >= n || s[i] != text[i]) {
            return false;
        }
    }
    return i == n;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK when both hold. */
static argentina_codigo_unico_de_identificacion_laboral_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK;
        }
    }
    return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH;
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
 * ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static argentina_codigo_unico_de_identificacion_laboral_result validate_compact(const char *s, size_t n) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    argentina_codigo_unico_de_identificacion_laboral_result r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK) {
        return r;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!(equals(s, 2, "20") || equals(s, 2, "23") || equals(s, 2, "24") || equals(s, 2, "27")
          || equals(s, 2, "30") || equals(s, 2, "33") || equals(s, 2, "34"))) {
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE;
    }
    uint32_t d[11];
    digits_of(s, n, d);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    uint32_t check = 11 - weighted_sum(d, 11, (const uint32_t[]){5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 10) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK : ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_validate(const char *value) {
    if (value == NULL) {
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS;
    }
    return argentina_codigo_unico_de_identificacion_laboral_validate_n(value, strlen(value));
}

argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH;
    }
    argentina_codigo_unico_de_identificacion_laboral_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool argentina_codigo_unico_de_identificacion_laboral_is_valid(const char *value) {
    return argentina_codigo_unico_de_identificacion_laboral_validate(value) == ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK;
}

bool argentina_codigo_unico_de_identificacion_laboral_is_valid_n(const char *value, size_t length) {
    return argentina_codigo_unico_de_identificacion_laboral_validate_n(value, length) == ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK;
}

size_t argentina_codigo_unico_de_identificacion_laboral_compact(const char *value, char *out, size_t out_size) {
    return argentina_codigo_unico_de_identificacion_laboral_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t argentina_codigo_unico_de_identificacion_laboral_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_parse(const char *value, argentina_codigo_unico_de_identificacion_laboral_value *out) {
    if (out == NULL) {
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    argentina_codigo_unico_de_identificacion_laboral_result result = argentina_codigo_unico_de_identificacion_laboral_validate(value);
    if (result != ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK) {
        return result;
    }
    if (argentina_codigo_unico_de_identificacion_laboral_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH;
    }
    return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK;
}

const char *argentina_codigo_unico_de_identificacion_laboral_describe(argentina_codigo_unico_de_identificacion_laboral_result result) {
    switch (result) {
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK:
        return "valid";
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH:
        return "the wrong number of characters";
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_DATE:
        return "an embedded date that is not a real calendar date";
    case ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
