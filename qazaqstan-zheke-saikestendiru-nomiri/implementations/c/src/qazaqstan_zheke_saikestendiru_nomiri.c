/*
 * qazaqstan_zheke_saikestendiru_nomiri.c: the Individual Identification Number (IIN) (Kazakhstan)
 * validator.
 *
 * The C twin of the Rust crate qazaqstan-zheke-saikestendiru-nomiri; the public API is documented
 * in include/qazaqstan_zheke_saikestendiru_nomiri.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * qazaqstan_zheke_saikestendiru_nomiri_ functions declared in the header.
 */
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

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
 * Length); QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK when both hold. */
static qazaqstan_zheke_saikestendiru_nomiri_result check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK;
        }
    }
    return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH;
}

/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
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

/* The sum of each digit times its weight, over as many digits as both arrays have (nd digits,
 * nw weights). Unsigned 32-bit arithmetic, as Rust's u32. */
static uint32_t weighted_sum(const uint32_t *d, size_t nd, const uint32_t *w, size_t nw) {
    uint32_t sum = 0;
    for (size_t i = 0; i < nd && i < nw; i++) {
        sum += d[i] * w[i];
    }
    return sum;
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
 * scheme's rules in order, returning the first rule broken, or
 * QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

static qazaqstan_zheke_saikestendiru_nomiri_result validate_compact(const char *s, size_t n) {
    // An IIN is twelve digits.
    qazaqstan_zheke_saikestendiru_nomiri_result r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK) {
        return r;
    }
    uint32_t d[12];
    digits_of(s, n, d);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    uint32_t century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!is_calendar_date(century + field(s, 2), field(s + 2, 2), field(s + 4, 2))) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    uint32_t check = weighted_sum(d, 12, (const uint32_t[]){1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}, 11) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weighted_sum(d, 12, (const uint32_t[]){3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}, 11) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK : QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM;
}

/* Removes separators; see the public compact function. */
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    return strip_separators(value, length, out, out_size);
}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_validate(const char *value) {
    if (value == NULL) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS;
    }
    return qazaqstan_zheke_saikestendiru_nomiri_validate_n(value, strlen(value));
}

qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_validate_n(const char *value, size_t length) {
    if (value == NULL) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS;
    }
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH;
    }
    qazaqstan_zheke_saikestendiru_nomiri_result result = validate_compact(s, n);
    if (s != buf) {
        free(s);
    }
    return result;
}

bool qazaqstan_zheke_saikestendiru_nomiri_is_valid(const char *value) {
    return qazaqstan_zheke_saikestendiru_nomiri_validate(value) == QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK;
}

bool qazaqstan_zheke_saikestendiru_nomiri_is_valid_n(const char *value, size_t length) {
    return qazaqstan_zheke_saikestendiru_nomiri_validate_n(value, length) == QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK;
}

size_t qazaqstan_zheke_saikestendiru_nomiri_compact(const char *value, char *out, size_t out_size) {
    return qazaqstan_zheke_saikestendiru_nomiri_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}

size_t qazaqstan_zheke_saikestendiru_nomiri_compact_n(const char *value, size_t length, char *out, size_t out_size) {
    if (out == NULL) {
        out_size = 0;
    }
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {
        out[n < out_size ? n : out_size - 1] = '\0';
    }
    return n;
}

qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_parse(const char *value, qazaqstan_zheke_saikestendiru_nomiri_value *out) {
    if (out == NULL) {
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS;
    }
    out->compact[0] = '\0';
    qazaqstan_zheke_saikestendiru_nomiri_result result = qazaqstan_zheke_saikestendiru_nomiri_validate(value);
    if (result != QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK) {
        return result;
    }
    if (qazaqstan_zheke_saikestendiru_nomiri_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\0';
        return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH;
    }
    return QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK;
}

const char *qazaqstan_zheke_saikestendiru_nomiri_describe(qazaqstan_zheke_saikestendiru_nomiri_result result) {
    switch (result) {
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK:
        return "valid";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS:
        return "characters that cannot appear in this identifier";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH:
        return "the wrong number of characters";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM:
        return "the check digit or check letter does not match";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE:
        return "an embedded date that is not a real calendar date";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE:
        return "a structural rule of the scheme is broken";
    }
    return "unknown result";
}
