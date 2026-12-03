/*
 * italia_codice_fiscale.c: the Italian Fiscal Code (CF) (Italy) validator.
 *
 * The C twin of the Rust crate italia-codice-fiscale; the public API is documented in
 * include/italia_codice_fiscale.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * italia_codice_fiscale_ functions declared in the header.
 */
#include "italia_codice_fiscale.h"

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

/* True when byte c is one of the bytes of the NUL-terminated set (Rust's b"...".contains(&c)).
 * The NUL byte itself is never in the set. */
static bool byte_in(char c, const char *set) {
    for (size_t i = 0; set[i] != '\0'; i++) {
        if (set[i] == c) {
            return true;
        }
    }
    return false;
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
 * scheme's rules in order, returning the first rule broken, or ITALIA_CODICE_FISCALE_OK when every
 * rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

// Omocodia: when two people would get the same code, digits are replaced (from the right)
// by these letters, L standing for 0, M for 1, ... V for 9.
static const char OMOCODIA[] = "LMNPQRSTUV";
// Month letters: A January, B February, C March, D April, E May, H June, L July,
// M August, P September, R October, S November, T December.
static const char MONTHS[] = "ABCDEHLMPRST";
// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
// fixed by the decree that defines the code. Even positions use the plain value.
static const uint32_t ODD[26] = {
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
};
// A "numeric" position holds a digit or, after omocodia, its replacement letter.
static bool numeric(char c) {
    return is_digit(c) || byte_in(c, OMOCODIA);
}
// Read a numeric position back as its digit, undoing any omocodia replacement. The
// position is always below 10, so the fallback to 0 is never used.
static uint32_t digit(char c) {
    for (uint32_t i = 0; OMOCODIA[i] != '\0'; i++) {
        if (OMOCODIA[i] == c) {
            return i;
        }
    }
    return (uint32_t)(unsigned char)((unsigned char)c - '0');
}
static italia_codice_fiscale_result validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s, n)) {
        return ITALIA_CODICE_FISCALE_CHARACTERS;
    }
    // Always sixteen characters (else Length).
    if (n != 16) {
        return ITALIA_CODICE_FISCALE_LENGTH;
    }
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    bool shape = is_upper(s, 6)
        && numeric(s[6])
        && numeric(s[7])
        && is_upper_letter(s[8])
        && numeric(s[9])
        && numeric(s[10])
        && is_upper_letter(s[11])
        && numeric(s[12]) && numeric(s[13]) && numeric(s[14])
        && is_upper_letter(s[15]);
    if (!shape) {
        return ITALIA_CODICE_FISCALE_STRUCTURE;
    }
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    uint32_t month = 0;
    bool found = false;
    for (uint32_t i = 0; MONTHS[i] != '\0'; i++) {
        if (MONTHS[i] == s[8]) {
            month = i;
            found = true;
            break;
        }
    }
    if (!found) {
        return ITALIA_CODICE_FISCALE_DATE;
    }
    // Positions 10-11 are the day of birth.
    uint32_t day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!is_month_day(month + 1, day)) {
        return ITALIA_CODICE_FISCALE_DATE;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    uint32_t sum = 0;
    for (size_t i = 0; i < 15; i++) {
        unsigned char c = (unsigned char)s[i];
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        unsigned char value = (unsigned char)(is_digit(s[i]) ? c - '0' : c - 'A');
        sum += i % 2 == 0 ? ODD[value] : (uint32_t)value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return (uint32_t)((unsigned char)s[15] - 'A') == sum % 26 ? ITALIA_CODICE_FISCALE_OK : ITALIA_CODICE_FISCALE_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        if (value[i] != ' ') {
            emit(out, out_size, len++, value[i]);
        }
    }
    return len;
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

italia_codice_fiscale_result italia_codice_fiscale_validate(const char *value) {
    if (value == NULL) {
        return ITALIA_CODICE_FISCALE_CHARACTERS;
    }
    return italia_codice_fiscale_validate_n(value, strlen(value));
}

italia_codice_fiscale_result italia_codice_fiscale_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return ITALIA_CODICE_FISCALE_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return ITALIA_CODICE_FISCALE_LENGTH;
    }
    italia_codice_fiscale_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool italia_codice_fiscale_is_valid(const char *value) {
    return italia_codice_fiscale_validate(value) == ITALIA_CODICE_FISCALE_OK;
}

bool italia_codice_fiscale_is_valid_n(const char *value, size_t length) {
    return italia_codice_fiscale_validate_n(value, length) == ITALIA_CODICE_FISCALE_OK;
}

size_t italia_codice_fiscale_compact(const char *value, char *out, size_t out_size) {
    return italia_codice_fiscale_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t italia_codice_fiscale_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

italia_codice_fiscale_result italia_codice_fiscale_parse(const char *value, italia_codice_fiscale_value *out) {
    if (out == NULL) {
        return ITALIA_CODICE_FISCALE_CHARACTERS;
    }
    out->compact[0] = '\0';
    italia_codice_fiscale_result result = italia_codice_fiscale_validate(value);
    if (result != ITALIA_CODICE_FISCALE_OK) {
        return result;
    }
    if (italia_codice_fiscale_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return ITALIA_CODICE_FISCALE_LENGTH;
    }
    return ITALIA_CODICE_FISCALE_OK;
}

const char *italia_codice_fiscale_describe(italia_codice_fiscale_result result) {
    switch (result) {
    case ITALIA_CODICE_FISCALE_OK:
        return "valid";
    case ITALIA_CODICE_FISCALE_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case ITALIA_CODICE_FISCALE_LENGTH:
        return "the wrong number of characters";
    case ITALIA_CODICE_FISCALE_CHECKSUM:
        return "the check digit or check letter does not match";
    case ITALIA_CODICE_FISCALE_DATE:
        return "an embedded date that is not a real calendar date";
    case ITALIA_CODICE_FISCALE_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
