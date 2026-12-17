/*
 * guatemala_codigo_unico_de_identificacion.c: the Unique Identification Code (CUI) (Guatemala)
 * validator.
 *
 * The C twin of the Rust crate guatemala-codigo-unico-de-identificacion; the public API is
 * documented in include/guatemala_codigo_unico_de_identificacion.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * guatemala_codigo_unico_de_identificacion_ functions declared in the header.
 */
#include "guatemala_codigo_unico_de_identificacion.h"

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
 * Length); GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK when both hold. */
static guatemala_codigo_unico_de_identificacion_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK;
        }
    }
    return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH;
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
 * GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static guatemala_codigo_unico_de_identificacion_result validate_compact(const char *s, size_t n) {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    static const uint32_t MUNICIPALITIES[22] = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
    // Digits only (else Characters), thirteen of them (else Length).
    guatemala_codigo_unico_de_identificacion_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK) {
        return r;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    uint32_t department = field(s + 9, 2);
    uint32_t municipality = field(s + 11, 2);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > 22) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE;
    }
    uint32_t count = MUNICIPALITIES[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 && municipality <= count) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK;
    }
    return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate(const char *value) {
    if (value == NULL) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS;
    }
    return guatemala_codigo_unico_de_identificacion_validate_n(value, strlen(value));
}

guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH;
    }
    guatemala_codigo_unico_de_identificacion_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool guatemala_codigo_unico_de_identificacion_is_valid(const char *value) {
    return guatemala_codigo_unico_de_identificacion_validate(value) == GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK;
}

bool guatemala_codigo_unico_de_identificacion_is_valid_n(const char *value, size_t length) {
    return guatemala_codigo_unico_de_identificacion_validate_n(value, length) == GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK;
}

size_t guatemala_codigo_unico_de_identificacion_compact(const char *value, char *out, size_t out_size) {
    return guatemala_codigo_unico_de_identificacion_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t guatemala_codigo_unico_de_identificacion_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_parse(const char *value, guatemala_codigo_unico_de_identificacion_value *out) {
    if (out == NULL) {
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS;
    }
    out->compact[0] = '\0';
    guatemala_codigo_unico_de_identificacion_result result = guatemala_codigo_unico_de_identificacion_validate(value);
    if (result != GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK) {
        return result;
    }
    if (guatemala_codigo_unico_de_identificacion_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH;
    }
    return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK;
}

const char *guatemala_codigo_unico_de_identificacion_describe(guatemala_codigo_unico_de_identificacion_result result) {
    switch (result) {
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK:
        return "valid";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH:
        return "the wrong number of characters";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHECKSUM:
        return "the check digit or check letter does not match";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_DATE:
        return "an embedded date that is not a real calendar date";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
