/*
 * hong_kong_identity_card.c: the Hong Kong Identity Card Number (Hong Kong) validator.
 *
 * The C twin of the Rust crate hong-kong-identity-card; the public API is documented in
 * include/hong_kong_identity_card.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * hong_kong_identity_card_ functions declared in the header.
 */
#include "hong_kong_identity_card.h"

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
 * scheme's rules in order, returning the first rule broken, or HONG_KONG_IDENTITY_CARD_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// Letter values: A is 10 through Z at 35.
static uint32_t letter(char c) {
    return (uint32_t)(c - 'A') + 10;
}
static hong_kong_identity_card_result validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!is_upper_alnum(s, n)) {
        return HONG_KONG_IDENTITY_CARD_CHARACTERS;
    }
    // The number of leading letters: one for most cards, two for some later series.
    size_t letters = 0;
    while (letters < n && is_upper_letter(s[letters])) {
        letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    bool shape = letters >= 1 && letters <= 2
        && n == letters + 7
        && is_digits(s + letters, 6)
        && (is_digit(s[n - 1]) || s[n - 1] == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return n >= 8 && n <= 9 ? HONG_KONG_IDENTITY_CARD_STRUCTURE : HONG_KONG_IDENTITY_CARD_LENGTH;
    }
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    uint32_t values[8];
    values[0] = letters == 1 ? 36 : letter(s[0]);
    values[1] = letter(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    digits_of(s + letters, 6, values + 2);
    // The eight values are weighted 9 down to 2 from the left.
    uint32_t sum = weighted_sum(values, 8, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2}, 8);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    uint32_t value = 11 - sum % 11;
    char expected;
    if (value == 11) {
        expected = '0';
    } else if (value == 10) {
        expected = 'A';
    } else {
        expected = (char)('0' + value);
    }
    // The computed character must equal the last character, else Checksum.
    return expected == s[n - 1] ? HONG_KONG_IDENTITY_CARD_OK : HONG_KONG_IDENTITY_CARD_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/' && c != '(' && c != ')') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

hong_kong_identity_card_result hong_kong_identity_card_validate(const char *value) {
    if (value == NULL) {
        return HONG_KONG_IDENTITY_CARD_CHARACTERS;
    }
    return hong_kong_identity_card_validate_n(value, strlen(value));
}

hong_kong_identity_card_result hong_kong_identity_card_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return HONG_KONG_IDENTITY_CARD_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return HONG_KONG_IDENTITY_CARD_LENGTH;
    }
    hong_kong_identity_card_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool hong_kong_identity_card_is_valid(const char *value) {
    return hong_kong_identity_card_validate(value) == HONG_KONG_IDENTITY_CARD_OK;
}

bool hong_kong_identity_card_is_valid_n(const char *value, size_t length) {
    return hong_kong_identity_card_validate_n(value, length) == HONG_KONG_IDENTITY_CARD_OK;
}

size_t hong_kong_identity_card_compact(const char *value, char *out, size_t out_size) {
    return hong_kong_identity_card_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t hong_kong_identity_card_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

hong_kong_identity_card_result hong_kong_identity_card_parse(const char *value, hong_kong_identity_card_value *out) {
    if (out == NULL) {
        return HONG_KONG_IDENTITY_CARD_CHARACTERS;
    }
    out->compact[0] = '\0';
    hong_kong_identity_card_result result = hong_kong_identity_card_validate(value);
    if (result != HONG_KONG_IDENTITY_CARD_OK) {
        return result;
    }
    if (hong_kong_identity_card_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return HONG_KONG_IDENTITY_CARD_LENGTH;
    }
    return HONG_KONG_IDENTITY_CARD_OK;
}

const char *hong_kong_identity_card_describe(hong_kong_identity_card_result result) {
    switch (result) {
    case HONG_KONG_IDENTITY_CARD_OK:
        return "valid";
    case HONG_KONG_IDENTITY_CARD_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case HONG_KONG_IDENTITY_CARD_LENGTH:
        return "the wrong number of characters";
    case HONG_KONG_IDENTITY_CARD_CHECKSUM:
        return "the check digit or check letter does not match";
    case HONG_KONG_IDENTITY_CARD_DATE:
        return "an embedded date that is not a real calendar date";
    case HONG_KONG_IDENTITY_CARD_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
