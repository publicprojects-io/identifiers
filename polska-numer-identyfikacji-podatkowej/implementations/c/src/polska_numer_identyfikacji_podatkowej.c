/*
 * polska_numer_identyfikacji_podatkowej.c: the Tax Identification Number (NIP) (Poland) validator.
 *
 * The C twin of the Rust crate polska-numer-identyfikacji-podatkowej; the public API is documented
 * in include/polska_numer_identyfikacji_podatkowej.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * polska_numer_identyfikacji_podatkowej_ functions declared in the header.
 */
#include "polska_numer_identyfikacji_podatkowej.h"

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
 * Length); POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK when both hold. */
static polska_numer_identyfikacji_podatkowej_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK;
        }
    }
    return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH;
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
 * POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static polska_numer_identyfikacji_podatkowej_result validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly ten (else Length).
    polska_numer_identyfikacji_podatkowej_result r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK) {
        return r;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    uint32_t d[10];
    digits_of(s, n, d);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){6, 5, 7, 2, 3, 4, 5, 6, 7}, 9) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder != 10 && remainder == d[9] ? POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK : POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_validate(const char *value) {
    if (value == NULL) {
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS;
    }
    return polska_numer_identyfikacji_podatkowej_validate_n(value, strlen(value));
}

polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH;
    }
    polska_numer_identyfikacji_podatkowej_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool polska_numer_identyfikacji_podatkowej_is_valid(const char *value) {
    return polska_numer_identyfikacji_podatkowej_validate(value) == POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK;
}

bool polska_numer_identyfikacji_podatkowej_is_valid_n(const char *value, size_t length) {
    return polska_numer_identyfikacji_podatkowej_validate_n(value, length) == POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK;
}

size_t polska_numer_identyfikacji_podatkowej_compact(const char *value, char *out, size_t out_size) {
    return polska_numer_identyfikacji_podatkowej_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t polska_numer_identyfikacji_podatkowej_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_parse(const char *value, polska_numer_identyfikacji_podatkowej_value *out) {
    if (out == NULL) {
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS;
    }
    out->compact[0] = '\0';
    polska_numer_identyfikacji_podatkowej_result result = polska_numer_identyfikacji_podatkowej_validate(value);
    if (result != POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK) {
        return result;
    }
    if (polska_numer_identyfikacji_podatkowej_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH;
    }
    return POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK;
}

const char *polska_numer_identyfikacji_podatkowej_describe(polska_numer_identyfikacji_podatkowej_result result) {
    switch (result) {
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK:
        return "valid";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH:
        return "the wrong number of characters";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM:
        return "the check digit or check letter does not match";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_DATE:
        return "an embedded date that is not a real calendar date";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
