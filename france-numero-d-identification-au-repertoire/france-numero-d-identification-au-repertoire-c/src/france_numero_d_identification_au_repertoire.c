/*
 * france_numero_d_identification_au_repertoire.c: the French Social Security Number (NIR) (France)
 * validator.
 *
 * The C twin of the Rust crate france-numero-d-identification-au-repertoire; the public API is
 * documented in include/france_numero_d_identification_au_repertoire.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * france_numero_d_identification_au_repertoire_ functions declared in the header.
 */
#include "france_numero_d_identification_au_repertoire.h"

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

/* digits (an all-digit string of n bytes) modulo m, digit by digit, so a long number needs no
 * big integers. */
static uint32_t modulo(const char *digits, size_t n, uint32_t m) {
    uint32_t r = 0;
    for (size_t i = 0; i < n; i++) {
        r = (r * 10 + (uint32_t)(unsigned char)((unsigned char)digits[i] - '0')) % m;
    }
    return r;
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
 * FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static france_numero_d_identification_au_repertoire_result validate_compact(const char *s, size_t n) {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (n == 0) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i]) && s[i] != 'A' && s[i] != 'B') {
            return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (n != 15) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const char *department = s + 5;
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!is_digits(s, 5)
        || !(is_digits(department, 2) || equals(department, 2, "2A") || equals(department, 2, "2B"))
        || !is_digits(s + 7, n - 7)) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    char body[13];
    memcpy(body, s, 13);
    if (body[6] == 'A') {
        body[5] = '1';
        body[6] = '9';
    } else if (body[6] == 'B') {
        body[5] = '1';
        body[6] = '8';
    }
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if ((uint64_t)(97 - modulo(body, 13, 97)) == number(s + 13, n - 13)) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK;
    }
    return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate(const char *value) {
    if (value == NULL) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS;
    }
    return france_numero_d_identification_au_repertoire_validate_n(value, strlen(value));
}

france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH;
    }
    france_numero_d_identification_au_repertoire_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool france_numero_d_identification_au_repertoire_is_valid(const char *value) {
    return france_numero_d_identification_au_repertoire_validate(value) == FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK;
}

bool france_numero_d_identification_au_repertoire_is_valid_n(const char *value, size_t length) {
    return france_numero_d_identification_au_repertoire_validate_n(value, length) == FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK;
}

size_t france_numero_d_identification_au_repertoire_compact(const char *value, char *out, size_t out_size) {
    return france_numero_d_identification_au_repertoire_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t france_numero_d_identification_au_repertoire_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_parse(const char *value, france_numero_d_identification_au_repertoire_value *out) {
    if (out == NULL) {
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS;
    }
    out->compact[0] = '\0';
    france_numero_d_identification_au_repertoire_result result = france_numero_d_identification_au_repertoire_validate(value);
    if (result != FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK) {
        return result;
    }
    if (france_numero_d_identification_au_repertoire_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH;
    }
    return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK;
}

const char *france_numero_d_identification_au_repertoire_describe(france_numero_d_identification_au_repertoire_result result) {
    switch (result) {
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK:
        return "valid";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH:
        return "the wrong number of characters";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM:
        return "the check digit or check letter does not match";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_DATE:
        return "an embedded date that is not a real calendar date";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
