/*
 * schweiz_ahv_nummer.c: the Swiss Social Security Number (AHV/AVS Number) (Switzerland) validator.
 *
 * The C twin of the Rust crate schweiz-ahv-nummer; the public API is documented in
 * include/schweiz_ahv_nummer.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * schweiz_ahv_nummer_ functions declared in the header.
 */
#include "schweiz_ahv_nummer.h"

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
 * Length); SCHWEIZ_AHV_NUMMER_OK when both hold. */
static schweiz_ahv_nummer_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return SCHWEIZ_AHV_NUMMER_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return SCHWEIZ_AHV_NUMMER_OK;
        }
    }
    return SCHWEIZ_AHV_NUMMER_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or SCHWEIZ_AHV_NUMMER_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static schweiz_ahv_nummer_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly thirteen (else Length).
    schweiz_ahv_nummer_result r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != SCHWEIZ_AHV_NUMMER_OK) {
        return r;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!starts_with(s, n, "756")) {
        return SCHWEIZ_AHV_NUMMER_STRUCTURE;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    uint32_t d[13];
    digits_of(s, n, d);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    uint32_t sum = 0;
    for (size_t i = 0; i < 12; i++) {
        sum += d[i] * (i % 2 == 0 ? 1u : 3u);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - sum % 10) % 10 == d[12] ? SCHWEIZ_AHV_NUMMER_OK : SCHWEIZ_AHV_NUMMER_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

schweiz_ahv_nummer_result schweiz_ahv_nummer_validate(const char *value) {
    if (value == NULL) {
        return SCHWEIZ_AHV_NUMMER_CHARACTERS;
    }
    return schweiz_ahv_nummer_validate_n(value, strlen(value));
}

schweiz_ahv_nummer_result schweiz_ahv_nummer_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SCHWEIZ_AHV_NUMMER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SCHWEIZ_AHV_NUMMER_LENGTH;
    }
    schweiz_ahv_nummer_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool schweiz_ahv_nummer_is_valid(const char *value) {
    return schweiz_ahv_nummer_validate(value) == SCHWEIZ_AHV_NUMMER_OK;
}

bool schweiz_ahv_nummer_is_valid_n(const char *value, size_t length) {
    return schweiz_ahv_nummer_validate_n(value, length) == SCHWEIZ_AHV_NUMMER_OK;
}

size_t schweiz_ahv_nummer_compact(const char *value, char *out, size_t out_size) {
    return schweiz_ahv_nummer_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t schweiz_ahv_nummer_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

schweiz_ahv_nummer_result schweiz_ahv_nummer_parse(const char *value, schweiz_ahv_nummer_value *out) {
    if (out == NULL) {
        return SCHWEIZ_AHV_NUMMER_CHARACTERS;
    }
    out->compact[0] = '\0';
    schweiz_ahv_nummer_result result = schweiz_ahv_nummer_validate(value);
    if (result != SCHWEIZ_AHV_NUMMER_OK) {
        return result;
    }
    if (schweiz_ahv_nummer_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SCHWEIZ_AHV_NUMMER_LENGTH;
    }
    return SCHWEIZ_AHV_NUMMER_OK;
}

const char *schweiz_ahv_nummer_describe(schweiz_ahv_nummer_result result) {
    switch (result) {
    case SCHWEIZ_AHV_NUMMER_OK:
        return "valid";
    case SCHWEIZ_AHV_NUMMER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SCHWEIZ_AHV_NUMMER_LENGTH:
        return "the wrong number of characters";
    case SCHWEIZ_AHV_NUMMER_CHECKSUM:
        return "the check digit or check letter does not match";
    case SCHWEIZ_AHV_NUMMER_DATE:
        return "an embedded date that is not a real calendar date";
    case SCHWEIZ_AHV_NUMMER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
