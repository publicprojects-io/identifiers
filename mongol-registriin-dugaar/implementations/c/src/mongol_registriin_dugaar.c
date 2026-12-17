/*
 * mongol_registriin_dugaar.c: the Civil Registration Number (Mongolia) validator.
 *
 * The C twin of the Rust crate mongol-registriin-dugaar; the public API is documented in
 * include/mongol_registriin_dugaar.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * mongol_registriin_dugaar_ functions declared in the header.
 */
#include "mongol_registriin_dugaar.h"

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
 * scheme's rules in order, returning the first rule broken, or MONGOL_REGISTRIIN_DUGAAR_OK when
 * every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү. In UTF-8 every
// one of these 35 letters is exactly two bytes, so the table is read two bytes at a time.
static const char LETTERS[] = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
// True when the two bytes at s[i] and s[i + 1] (both within n) encode one of the letters.
// Comparing whole encodings means an invalid or truncated UTF-8 sequence never matches.
static bool letter_at(const char *s, size_t n, size_t i) {
    if (i + 1 >= n) {
        return false;
    }
    for (size_t k = 0; LETTERS[k] != '\0'; k += 2) {
        if (s[i] == LETTERS[k] && s[i + 1] == LETTERS[k + 1]) {
            return true;
        }
    }
    return false;
}
static mongol_registriin_dugaar_result validate_compact(const char *s, size_t n) {
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters. Walk the value one character at a time,
    // counting characters (not bytes) and remembering what kind each one is.
    if (n == 0) {
        return MONGOL_REGISTRIIN_DUGAAR_CHARACTERS;
    }
    // Kinds of the first ten characters: true for a letter, false for a digit.
    bool is_letter[10];
    size_t count = 0;
    size_t i = 0;
    while (i < n) {
        bool letter;
        if (is_digit(s[i])) {
            letter = false;
            i += 1;
        } else if (letter_at(s, n, i)) {
            letter = true;
            i += 2;
        } else {
            return MONGOL_REGISTRIIN_DUGAAR_CHARACTERS;
        }
        if (count < 10) {
            is_letter[count] = letter;
        }
        count++;
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (count != 10) {
        return MONGOL_REGISTRIIN_DUGAAR_LENGTH;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    bool shape = is_letter[0] && is_letter[1];
    for (size_t k = 2; k < 10; k++) {
        shape = shape && !is_letter[k];
    }
    if (!shape) {
        return MONGOL_REGISTRIIN_DUGAAR_STRUCTURE;
    }
    // The eight digits, now ASCII, are the last eight bytes (each letter is two bytes).
    const char *d = s + 4;
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    uint32_t month = field(d + 2, 2);
    uint32_t year;
    if (month > 20) {
        year = 2000 + field(d, 2);
        month -= 20;
    } else {
        year = 1900 + field(d, 2);
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    if (is_calendar_date(year, month, field(d + 4, 2))) {
        return MONGOL_REGISTRIIN_DUGAAR_OK;
    }
    return MONGOL_REGISTRIIN_DUGAAR_DATE;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

mongol_registriin_dugaar_result mongol_registriin_dugaar_validate(const char *value) {
    if (value == NULL) {
        return MONGOL_REGISTRIIN_DUGAAR_CHARACTERS;
    }
    return mongol_registriin_dugaar_validate_n(value, strlen(value));
}

mongol_registriin_dugaar_result mongol_registriin_dugaar_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return MONGOL_REGISTRIIN_DUGAAR_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return MONGOL_REGISTRIIN_DUGAAR_LENGTH;
    }
    mongol_registriin_dugaar_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool mongol_registriin_dugaar_is_valid(const char *value) {
    return mongol_registriin_dugaar_validate(value) == MONGOL_REGISTRIIN_DUGAAR_OK;
}

bool mongol_registriin_dugaar_is_valid_n(const char *value, size_t length) {
    return mongol_registriin_dugaar_validate_n(value, length) == MONGOL_REGISTRIIN_DUGAAR_OK;
}

size_t mongol_registriin_dugaar_compact(const char *value, char *out, size_t out_size) {
    return mongol_registriin_dugaar_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t mongol_registriin_dugaar_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

mongol_registriin_dugaar_result mongol_registriin_dugaar_parse(const char *value, mongol_registriin_dugaar_value *out) {
    if (out == NULL) {
        return MONGOL_REGISTRIIN_DUGAAR_CHARACTERS;
    }
    out->compact[0] = '\0';
    mongol_registriin_dugaar_result result = mongol_registriin_dugaar_validate(value);
    if (result != MONGOL_REGISTRIIN_DUGAAR_OK) {
        return result;
    }
    if (mongol_registriin_dugaar_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return MONGOL_REGISTRIIN_DUGAAR_LENGTH;
    }
    return MONGOL_REGISTRIIN_DUGAAR_OK;
}

const char *mongol_registriin_dugaar_describe(mongol_registriin_dugaar_result result) {
    switch (result) {
    case MONGOL_REGISTRIIN_DUGAAR_OK:
        return "valid";
    case MONGOL_REGISTRIIN_DUGAAR_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case MONGOL_REGISTRIIN_DUGAAR_LENGTH:
        return "the wrong number of characters";
    case MONGOL_REGISTRIIN_DUGAAR_CHECKSUM:
        return "the check digit or check letter does not match";
    case MONGOL_REGISTRIIN_DUGAAR_DATE:
        return "an embedded date that is not a real calendar date";
    case MONGOL_REGISTRIIN_DUGAAR_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
