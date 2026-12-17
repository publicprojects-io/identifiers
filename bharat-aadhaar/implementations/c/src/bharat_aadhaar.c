/*
 * bharat_aadhaar.c: the Aadhaar (India) validator.
 *
 * The C twin of the Rust crate bharat-aadhaar; the public API is documented in
 * include/bharat_aadhaar.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * bharat_aadhaar_ functions declared in the header.
 */
#include "bharat_aadhaar.h"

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
 * Length); BHARAT_AADHAAR_OK when both hold. */
static bharat_aadhaar_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return BHARAT_AADHAAR_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return BHARAT_AADHAAR_OK;
        }
    }
    return BHARAT_AADHAAR_LENGTH;
}

/* True when digits (n bytes, check digit last) passes the Verhoeff check. */
static bool verhoeff_valid(const char *digits, size_t n) {
    static const unsigned char D[10][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
        {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
        {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
        {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
        {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
        {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
        {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
        {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
        {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
    };
    static const unsigned char P[8][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
        {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
        {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
        {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
        {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
        {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
        {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
    };
    if (!is_digits(digits, n)) {
        return false;
    }
    unsigned c = 0;
    for (size_t i = 0; i < n; i++) {
        c = D[c][P[i % 8][digits[n - 1 - i] - '0']];
    }
    return c == 0;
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
 * scheme's rules in order, returning the first rule broken, or BHARAT_AADHAAR_OK when every rule
 * passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static bharat_aadhaar_result validate_compact(const char *s, size_t n) {
    // An Aadhaar number is always twelve digits.
    bharat_aadhaar_result r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != BHARAT_AADHAAR_OK) {
        return r;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' || s[0] == '1') {
        return BHARAT_AADHAAR_STRUCTURE;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeff_valid(s, n) ? BHARAT_AADHAAR_OK : BHARAT_AADHAAR_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

bharat_aadhaar_result bharat_aadhaar_validate(const char *value) {
    if (value == NULL) {
        return BHARAT_AADHAAR_CHARACTERS;
    }
    return bharat_aadhaar_validate_n(value, strlen(value));
}

bharat_aadhaar_result bharat_aadhaar_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return BHARAT_AADHAAR_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return BHARAT_AADHAAR_LENGTH;
    }
    bharat_aadhaar_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool bharat_aadhaar_is_valid(const char *value) {
    return bharat_aadhaar_validate(value) == BHARAT_AADHAAR_OK;
}

bool bharat_aadhaar_is_valid_n(const char *value, size_t length) {
    return bharat_aadhaar_validate_n(value, length) == BHARAT_AADHAAR_OK;
}

size_t bharat_aadhaar_compact(const char *value, char *out, size_t out_size) {
    return bharat_aadhaar_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t bharat_aadhaar_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

bharat_aadhaar_result bharat_aadhaar_parse(const char *value, bharat_aadhaar_value *out) {
    if (out == NULL) {
        return BHARAT_AADHAAR_CHARACTERS;
    }
    out->compact[0] = '\0';
    bharat_aadhaar_result result = bharat_aadhaar_validate(value);
    if (result != BHARAT_AADHAAR_OK) {
        return result;
    }
    if (bharat_aadhaar_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return BHARAT_AADHAAR_LENGTH;
    }
    return BHARAT_AADHAAR_OK;
}

const char *bharat_aadhaar_describe(bharat_aadhaar_result result) {
    switch (result) {
    case BHARAT_AADHAAR_OK:
        return "valid";
    case BHARAT_AADHAAR_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case BHARAT_AADHAAR_LENGTH:
        return "the wrong number of characters";
    case BHARAT_AADHAAR_CHECKSUM:
        return "the check digit or check letter does not match";
    case BHARAT_AADHAAR_DATE:
        return "an embedded date that is not a real calendar date";
    case BHARAT_AADHAAR_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
