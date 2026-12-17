/*
 * bharat_ayushman_bharat_health_account_number.c: the Ayushman Bharat Health Account (ABHA) Number
 * (India) validator.
 *
 * The C twin of the Rust crate bharat-ayushman-bharat-health-account-number; the public API is
 * documented in include/bharat_ayushman_bharat_health_account_number.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * bharat_ayushman_bharat_health_account_number_ functions declared in the header.
 */
#include "bharat_ayushman_bharat_health_account_number.h"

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
 * Length); BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK when both hold. */
static bharat_ayushman_bharat_health_account_number_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK;
        }
    }
    return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH;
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
 * BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static bharat_ayushman_bharat_health_account_number_result validate_compact(const char *s, size_t n) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){14}, 1);
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_validate(const char *value) {
    if (value == NULL) {
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS;
    }
    return bharat_ayushman_bharat_health_account_number_validate_n(value, strlen(value));
}

bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH;
    }
    bharat_ayushman_bharat_health_account_number_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool bharat_ayushman_bharat_health_account_number_is_valid(const char *value) {
    return bharat_ayushman_bharat_health_account_number_validate(value) == BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK;
}

bool bharat_ayushman_bharat_health_account_number_is_valid_n(const char *value, size_t length) {
    return bharat_ayushman_bharat_health_account_number_validate_n(value, length) == BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK;
}

size_t bharat_ayushman_bharat_health_account_number_compact(const char *value, char *out, size_t out_size) {
    return bharat_ayushman_bharat_health_account_number_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t bharat_ayushman_bharat_health_account_number_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_parse(const char *value, bharat_ayushman_bharat_health_account_number_value *out) {
    if (out == NULL) {
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS;
    }
    out->compact[0] = '\0';
    bharat_ayushman_bharat_health_account_number_result result = bharat_ayushman_bharat_health_account_number_validate(value);
    if (result != BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK) {
        return result;
    }
    if (bharat_ayushman_bharat_health_account_number_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH;
    }
    return BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK;
}

const char *bharat_ayushman_bharat_health_account_number_describe(bharat_ayushman_bharat_health_account_number_result result) {
    switch (result) {
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK:
        return "valid";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH:
        return "the wrong number of characters";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHECKSUM:
        return "the check digit or check letter does not match";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_DATE:
        return "an embedded date that is not a real calendar date";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
