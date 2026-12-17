/*
 * turkiye_tc_kimlik_numarasi.c: the Turkish Republic Identity Number (Turkey) validator.
 *
 * The C twin of the Rust crate turkiye-tc-kimlik-numarasi; the public API is documented in
 * include/turkiye_tc_kimlik_numarasi.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * turkiye_tc_kimlik_numarasi_ functions declared in the header.
 */
#include "turkiye_tc_kimlik_numarasi.h"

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

/* True when s (n bytes) begins with the NUL-terminated prefix (Rust's s.starts_with(prefix)). */
static bool starts_with(const char *s, size_t n, const char *prefix) {
    size_t i = 0;
    for (; prefix[i] != '\0'; i++) {
        if (i >= n || s[i] != prefix[i]) {
            return false;
        }
    }
    return true;
}

/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); TURKIYE_TC_KIMLIK_NUMARASI_OK when both hold. */
static turkiye_tc_kimlik_numarasi_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return TURKIYE_TC_KIMLIK_NUMARASI_OK;
        }
    }
    return TURKIYE_TC_KIMLIK_NUMARASI_LENGTH;
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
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
 * scheme's rules in order, returning the first rule broken, or TURKIYE_TC_KIMLIK_NUMARASI_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static turkiye_tc_kimlik_numarasi_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly eleven (else Length).
    turkiye_tc_kimlik_numarasi_result r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != TURKIYE_TC_KIMLIK_NUMARASI_OK) {
        return r;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (starts_with(s, n, "0")) {
        return TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    uint32_t u[11];
    digits_of(s, n, u);
    int64_t d[11];
    for (size_t i = 0; i < 11; i++) {
        d[i] = (int64_t)u[i];
    }
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    int64_t odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    int64_t even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // rem_euclid keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 != d[9]) {
        return TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    int64_t total = 0;
    for (size_t i = 0; i < 10; i++) {
        total += d[i];
    }
    return total % 10 == d[10] ? TURKIYE_TC_KIMLIK_NUMARASI_OK : TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_validate(const char *value) {
    if (value == NULL) {
        return TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS;
    }
    return turkiye_tc_kimlik_numarasi_validate_n(value, strlen(value));
}

turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return TURKIYE_TC_KIMLIK_NUMARASI_LENGTH;
    }
    turkiye_tc_kimlik_numarasi_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool turkiye_tc_kimlik_numarasi_is_valid(const char *value) {
    return turkiye_tc_kimlik_numarasi_validate(value) == TURKIYE_TC_KIMLIK_NUMARASI_OK;
}

bool turkiye_tc_kimlik_numarasi_is_valid_n(const char *value, size_t length) {
    return turkiye_tc_kimlik_numarasi_validate_n(value, length) == TURKIYE_TC_KIMLIK_NUMARASI_OK;
}

size_t turkiye_tc_kimlik_numarasi_compact(const char *value, char *out, size_t out_size) {
    return turkiye_tc_kimlik_numarasi_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t turkiye_tc_kimlik_numarasi_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_parse(const char *value, turkiye_tc_kimlik_numarasi_value *out) {
    if (out == NULL) {
        return TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS;
    }
    out->compact[0] = '\0';
    turkiye_tc_kimlik_numarasi_result result = turkiye_tc_kimlik_numarasi_validate(value);
    if (result != TURKIYE_TC_KIMLIK_NUMARASI_OK) {
        return result;
    }
    if (turkiye_tc_kimlik_numarasi_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return TURKIYE_TC_KIMLIK_NUMARASI_LENGTH;
    }
    return TURKIYE_TC_KIMLIK_NUMARASI_OK;
}

const char *turkiye_tc_kimlik_numarasi_describe(turkiye_tc_kimlik_numarasi_result result) {
    switch (result) {
    case TURKIYE_TC_KIMLIK_NUMARASI_OK:
        return "valid";
    case TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case TURKIYE_TC_KIMLIK_NUMARASI_LENGTH:
        return "the wrong number of characters";
    case TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM:
        return "the check digit or check letter does not match";
    case TURKIYE_TC_KIMLIK_NUMARASI_DATE:
        return "an embedded date that is not a real calendar date";
    case TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
