/*
 * costa_rica_cedula_de_identidad.c: the Identity Card Number (Costa Rica) validator.
 *
 * The C twin of the Rust crate costa-rica-cedula-de-identidad; the public API is documented in
 * include/costa_rica_cedula_de_identidad.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * costa_rica_cedula_de_identidad_ functions declared in the header.
 */
#include "costa_rica_cedula_de_identidad.h"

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
 * Length); COSTA_RICA_CEDULA_DE_IDENTIDAD_OK when both hold. */
static costa_rica_cedula_de_identidad_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return COSTA_RICA_CEDULA_DE_IDENTIDAD_OK;
        }
    }
    return COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH;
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
 * scheme's rules in order, returning the first rule broken, or COSTA_RICA_CEDULA_DE_IDENTIDAD_OK
 * when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static costa_rica_cedula_de_identidad_result validate_compact(const char *s, size_t n) {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    costa_rica_cedula_de_identidad_result r = check_digits(s, n, (const size_t[]){9, 10}, 2);
    if (r != COSTA_RICA_CEDULA_DE_IDENTIDAD_OK) {
        return r;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if (n == 10) {
        if (s[0] != '0') {
            return COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE;
        }
        s++;
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if (s[0] == '0') {
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE;
    }
    return COSTA_RICA_CEDULA_DE_IDENTIDAD_OK;
}
/* The UTF-8 encodings of the Unicode White_Space characters, which Rust's str trim removes:
 * U+0009 to U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F,
 * U+205F and U+3000. */
static const char *const WHITE_SPACE[] = {
    "\x09", "\x0a", "\x0b", "\x0c", "\x0d", "\x20", "\xc2\x85", "\xc2\xa0", "\xe1\x9a\x80",
    "\xe2\x80\x80", "\xe2\x80\x81", "\xe2\x80\x82", "\xe2\x80\x83", "\xe2\x80\x84", "\xe2\x80\x85",
    "\xe2\x80\x86", "\xe2\x80\x87", "\xe2\x80\x88", "\xe2\x80\x89", "\xe2\x80\x8a", "\xe2\x80\xa8",
    "\xe2\x80\xa9", "\xe2\x80\xaf", "\xe2\x81\x9f", "\xe3\x80\x80",
};
/* The byte length of the white-space character that s (n bytes) starts with when from_end is
 * false, or ends with when it is true; 0 when there is none. */
static size_t white_space_at(const char *s, size_t n, bool from_end) {
    for (size_t k = 0; k < sizeof WHITE_SPACE / sizeof WHITE_SPACE[0]; k++) {
        const char *w = WHITE_SPACE[k];
        size_t len = strlen(w);
        if (len <= n && memcmp(from_end ? s + n - len : s, w, len) == 0) {
            return len;
        }
    }
    return 0;
}
/* Writes the digit string p (len bytes, at most four) left-padded with zeros to four digits at
 * position at of out; returns the next position. */
static size_t emit_padded(const char *p, size_t len, char *out, size_t out_size, size_t at) {
    for (size_t i = len; i < 4; i++) {
        emit(out, out_size, at++, '0');
    }
    for (size_t i = 0; i < len; i++) {
        emit(out, out_size, at++, p[i]);
    }
    return at;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Trim white space as Rust's str trim does (the Unicode White_Space set), from the front
    // and then from the back of what remains.
    const char *t = value;
    size_t tn = length;
    size_t w;
    while ((w = white_space_at(t, tn, false)) > 0) {
        t += w;
        tn -= w;
    }
    while ((w = white_space_at(t, tn, true)) > 0) {
        tn -= w;
    }
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    // Only three parts can match, so the first three are kept and the rest are just counted.
    const char *part[3] = {t, t, t};
    size_t part_len[3] = {0, 0, 0};
    size_t parts = 1;
    size_t from = 0;
    for (size_t i = 0; i <= tn; i++) {
        if (i == tn || t[i] == '-') {
            if (parts <= 3) {
                part[parts - 1] = t + from;
                part_len[parts - 1] = i - from;
            }
            if (i < tn) {
                parts++;
            }
            from = i + 1;
        }
    }
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts == 3 && is_digits(part[0], part_len[0]) && is_digits(part[1], part_len[1]) &&
        is_digits(part[2], part_len[2]) && part_len[0] == 1 && part_len[1] <= 4 && part_len[2] <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        size_t at = 0;
        emit(out, out_size, at++, part[0][0]);
        at = emit_padded(part[1], part_len[1], out, out_size, at);
        at = emit_padded(part[2], part_len[2], out, out_size, at);
        return at;
    }
    // Any other written form: just remove separators and let validate_compact judge it.
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

costa_rica_cedula_de_identidad_result costa_rica_cedula_de_identidad_validate(const char *value) {
    if (value == NULL) {
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    return costa_rica_cedula_de_identidad_validate_n(value, strlen(value));
}

costa_rica_cedula_de_identidad_result costa_rica_cedula_de_identidad_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH;
    }
    costa_rica_cedula_de_identidad_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool costa_rica_cedula_de_identidad_is_valid(const char *value) {
    return costa_rica_cedula_de_identidad_validate(value) == COSTA_RICA_CEDULA_DE_IDENTIDAD_OK;
}

bool costa_rica_cedula_de_identidad_is_valid_n(const char *value, size_t length) {
    return costa_rica_cedula_de_identidad_validate_n(value, length) == COSTA_RICA_CEDULA_DE_IDENTIDAD_OK;
}

size_t costa_rica_cedula_de_identidad_compact(const char *value, char *out, size_t out_size) {
    return costa_rica_cedula_de_identidad_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t costa_rica_cedula_de_identidad_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

costa_rica_cedula_de_identidad_result costa_rica_cedula_de_identidad_parse(const char *value, costa_rica_cedula_de_identidad_value *out) {
    if (out == NULL) {
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS;
    }
    out->compact[0] = '\0';
    costa_rica_cedula_de_identidad_result result = costa_rica_cedula_de_identidad_validate(value);
    if (result != COSTA_RICA_CEDULA_DE_IDENTIDAD_OK) {
        return result;
    }
    if (costa_rica_cedula_de_identidad_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH;
    }
    return COSTA_RICA_CEDULA_DE_IDENTIDAD_OK;
}

const char *costa_rica_cedula_de_identidad_describe(costa_rica_cedula_de_identidad_result result) {
    switch (result) {
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_OK:
        return "valid";
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH:
        return "the wrong number of characters";
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_CHECKSUM:
        return "the check digit or check letter does not match";
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_DATE:
        return "an embedded date that is not a real calendar date";
    case COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
