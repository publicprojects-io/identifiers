/*
 * portugal_numero_de_identificacao_fiscal.c: the Tax Identification Number (NIF) (Portugal)
 * validator.
 *
 * The C twin of the Rust crate portugal-numero-de-identificacao-fiscal; the public API is
 * documented in include/portugal_numero_de_identificacao_fiscal.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * portugal_numero_de_identificacao_fiscal_ functions declared in the header.
 */
#include "portugal_numero_de_identificacao_fiscal.h"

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
 * Length); PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK when both hold. */
static portugal_numero_de_identificacao_fiscal_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK;
        }
    }
    return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH;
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
 * PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static portugal_numero_de_identificacao_fiscal_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly nine (else Length).
    portugal_numero_de_identificacao_fiscal_result r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK) {
        return r;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    uint32_t d[9];
    digits_of(s, n, d);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    uint32_t check = 11 - weighted_sum(d, 9, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2}, 8) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) == d[8] ? PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK : PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate(const char *value) {
    if (value == NULL) {
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS;
    }
    return portugal_numero_de_identificacao_fiscal_validate_n(value, strlen(value));
}

portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH;
    }
    portugal_numero_de_identificacao_fiscal_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool portugal_numero_de_identificacao_fiscal_is_valid(const char *value) {
    return portugal_numero_de_identificacao_fiscal_validate(value) == PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK;
}

bool portugal_numero_de_identificacao_fiscal_is_valid_n(const char *value, size_t length) {
    return portugal_numero_de_identificacao_fiscal_validate_n(value, length) == PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK;
}

size_t portugal_numero_de_identificacao_fiscal_compact(const char *value, char *out, size_t out_size) {
    return portugal_numero_de_identificacao_fiscal_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t portugal_numero_de_identificacao_fiscal_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_parse(const char *value, portugal_numero_de_identificacao_fiscal_value *out) {
    if (out == NULL) {
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS;
    }
    out->compact[0] = '\0';
    portugal_numero_de_identificacao_fiscal_result result = portugal_numero_de_identificacao_fiscal_validate(value);
    if (result != PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK) {
        return result;
    }
    if (portugal_numero_de_identificacao_fiscal_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH;
    }
    return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK;
}

const char *portugal_numero_de_identificacao_fiscal_describe(portugal_numero_de_identificacao_fiscal_result result) {
    switch (result) {
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK:
        return "valid";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH:
        return "the wrong number of characters";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM:
        return "the check digit or check letter does not match";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_DATE:
        return "an embedded date that is not a real calendar date";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
