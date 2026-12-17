/*
 * singapore_national_registration_identity_card.c: the National Registration Identity Card Number
 * (NRIC) / Foreign Identification Number (FIN) (Singapore) validator.
 *
 * The C twin of the Rust crate singapore-national-registration-identity-card; the public API is
 * documented in include/singapore_national_registration_identity_card.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * singapore_national_registration_identity_card_ functions declared in the header.
 */
#include "singapore_national_registration_identity_card.h"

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
 * SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static singapore_national_registration_identity_card_result validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!is_upper_alnum(s, n)) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (n != 9) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!(s[0] == 'S' || s[0] == 'T' || s[0] == 'F' || s[0] == 'G') || !is_digits(s + 1, 7)
        || !is_upper_letter(s[8])) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    uint32_t offset = (s[0] == 'T' || s[0] == 'G') ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    uint32_t d[7];
    digits_of(s + 1, 7, d);
    uint32_t sum = weighted_sum(d, 7, (const uint32_t[]){2, 7, 6, 5, 4, 3, 2}, 7) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const char *table = (s[0] == 'S' || s[0] == 'T') ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == s[8] ? SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK : SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

singapore_national_registration_identity_card_result singapore_national_registration_identity_card_validate(const char *value) {
    if (value == NULL) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS;
    }
    return singapore_national_registration_identity_card_validate_n(value, strlen(value));
}

singapore_national_registration_identity_card_result singapore_national_registration_identity_card_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH;
    }
    singapore_national_registration_identity_card_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool singapore_national_registration_identity_card_is_valid(const char *value) {
    return singapore_national_registration_identity_card_validate(value) == SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK;
}

bool singapore_national_registration_identity_card_is_valid_n(const char *value, size_t length) {
    return singapore_national_registration_identity_card_validate_n(value, length) == SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK;
}

size_t singapore_national_registration_identity_card_compact(const char *value, char *out, size_t out_size) {
    return singapore_national_registration_identity_card_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t singapore_national_registration_identity_card_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

singapore_national_registration_identity_card_result singapore_national_registration_identity_card_parse(const char *value, singapore_national_registration_identity_card_value *out) {
    if (out == NULL) {
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS;
    }
    out->compact[0] = '\0';
    singapore_national_registration_identity_card_result result = singapore_national_registration_identity_card_validate(value);
    if (result != SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK) {
        return result;
    }
    if (singapore_national_registration_identity_card_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH;
    }
    return SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK;
}

const char *singapore_national_registration_identity_card_describe(singapore_national_registration_identity_card_result result) {
    switch (result) {
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK:
        return "valid";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH:
        return "the wrong number of characters";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM:
        return "the check digit or check letter does not match";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_DATE:
        return "an embedded date that is not a real calendar date";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
