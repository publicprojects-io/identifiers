/*
 * mexico_clave_unica_de_registro_de_poblacion.c: the Unique Population Registry Code (CURP)
 * (Mexico) validator.
 *
 * The C twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion; the public API is
 * documented in include/mexico_clave_unica_de_registro_de_poblacion.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * mexico_clave_unica_de_registro_de_poblacion_ functions declared in the header.
 */
#include "mexico_clave_unica_de_registro_de_poblacion.h"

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

/* True when s (n bytes) is non-empty and every byte is an ASCII upper-case letter. */
static bool is_upper(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_upper_letter(s[i])) {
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

/* True when every byte of s (n bytes) is ASCII (Rust's str::is_ascii; true when empty). */
static bool is_ascii(const char *s, size_t n) {
    for (size_t i = 0; i < n; i++) {
        if ((unsigned char)s[i] >= 0x80) {
            return false;
        }
    }
    return true;
}

/* The number of characters (Unicode code points) of the UTF-8 string s (n bytes), as Rust's
 * s.chars().count(): every byte that is not a continuation byte (10xxxxxx) starts one. */
static size_t char_count(const char *s, size_t n) {
    size_t count = 0;
    for (size_t i = 0; i < n; i++) {
        if (((unsigned char)s[i] & 0xC0) != 0x80) {
            count++;
        }
    }
    return count;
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

/* The decimal value of a short all-digit field (a day, a month, a year); saturates at
 * UINT32_MAX. */
static uint32_t field(const char *s, size_t n) {
    uint64_t value = number(s, n);
    return value > UINT32_MAX ? UINT32_MAX : (uint32_t)value;
}

/* True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
static bool is_calendar_date(uint32_t year, uint32_t month, uint32_t day) {
    bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    uint32_t last;
    switch (month) {
    case 1: case 3: case 5: case 7: case 8: case 10: case 12:
        last = 31;
        break;
    case 4: case 6: case 9: case 11:
        last = 30;
        break;
    case 2:
        last = leap ? 29 : 28;
        break;
    default:
        return false;
    }
    return day >= 1 && day <= last;
}

/* True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known. */
static bool is_month_day(uint32_t month, uint32_t day) {
    return is_calendar_date(2000, month, day);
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
 * MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
// 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
static uint32_t curp_value(char c) {
    if (is_digit(c)) {
        return (uint32_t)(c - '0');
    }
    if (c >= 'A' && c <= 'N') {
        return (uint32_t)(c - 'A') + 10;
    }
    return (uint32_t)(c - 'A') + 11;
}
static mexico_clave_unica_de_registro_de_poblacion_result validate_compact(const char *s, size_t n) {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (n == 0) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS;
    }
    for (size_t i = 0; i < n; i++) {
        if (is_digit(s[i]) || is_upper_letter(s[i])) {
            continue;
        }
        // Ñ is U+00D1, the two bytes C3 91 in UTF-8.
        if ((unsigned char)s[i] == 0xC3 && i + 1 < n && (unsigned char)s[i + 1] == 0x91) {
            i++;
            continue;
        }
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (char_count(s, n) != 18) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if (!is_ascii(s, n)) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    bool shape = is_upper(s, 4)
        && is_digits(s + 4, 6)
        && (s[10] == 'H' || s[10] == 'M' || s[10] == 'X')
        && is_upper(s + 11, 5)
        && is_upper_alnum(s + 16, 1)
        && is_digit(s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!is_month_day(field(s + 6, 2), field(s + 8, 2))) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE;
    }
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    uint32_t sum = 0;
    for (size_t i = 0; i < 17; i++) {
        sum += curp_value(s[i]) * (uint32_t)(18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == (uint32_t)(s[17] - '0') ? MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK : MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_validate(const char *value) {
    if (value == NULL) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS;
    }
    return mexico_clave_unica_de_registro_de_poblacion_validate_n(value, strlen(value));
}

mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH;
    }
    mexico_clave_unica_de_registro_de_poblacion_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool mexico_clave_unica_de_registro_de_poblacion_is_valid(const char *value) {
    return mexico_clave_unica_de_registro_de_poblacion_validate(value) == MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK;
}

bool mexico_clave_unica_de_registro_de_poblacion_is_valid_n(const char *value, size_t length) {
    return mexico_clave_unica_de_registro_de_poblacion_validate_n(value, length) == MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK;
}

size_t mexico_clave_unica_de_registro_de_poblacion_compact(const char *value, char *out, size_t out_size) {
    return mexico_clave_unica_de_registro_de_poblacion_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t mexico_clave_unica_de_registro_de_poblacion_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_parse(const char *value, mexico_clave_unica_de_registro_de_poblacion_value *out) {
    if (out == NULL) {
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS;
    }
    out->compact[0] = '\0';
    mexico_clave_unica_de_registro_de_poblacion_result result = mexico_clave_unica_de_registro_de_poblacion_validate(value);
    if (result != MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK) {
        return result;
    }
    if (mexico_clave_unica_de_registro_de_poblacion_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH;
    }
    return MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK;
}

const char *mexico_clave_unica_de_registro_de_poblacion_describe(mexico_clave_unica_de_registro_de_poblacion_result result) {
    switch (result) {
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK:
        return "valid";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH:
        return "the wrong number of characters";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM:
        return "the check digit or check letter does not match";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE:
        return "an embedded date that is not a real calendar date";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
