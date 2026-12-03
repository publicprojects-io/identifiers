/**
 * @file hanguk_jumin_deungnok_beonho.h
 * @brief Validate the Resident Registration Number (RRN) of South Korea (주민등록번호 (Jumin Deungnok
 *     Beonho)).
 *
 * Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
 * the seventh digit encodes sex and birth century; digits eight through eleven encode place of
 * registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
 * the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this
 * number.
 *
 * Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
 * 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
 * digit, so the old check is not applied: only the date.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS: a character outside the identifier's alphabet, such as
 *   a letter where only digits belong, a lower-case letter, or a symbol.
 * - HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH: too few or too many characters once separators are
 *   removed.
 * - HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate hanguk-jumin-deungnok-beonho: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef HANGUK_JUMIN_DEUNGNOK_BEONHO_H
#define HANGUK_JUMIN_DEUNGNOK_BEONHO_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: HANGUK_JUMIN_DEUNGNOK_BEONHO_OK, or why the identifier failed (which
 * rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with hanguk_jumin_deungnok_beonho_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum hanguk_jumin_deungnok_beonho_result {
    /** Every rule passes: the value is well formed. */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    HANGUK_JUMIN_DEUNGNOK_BEONHO_STRUCTURE = 5,
} hanguk_jumin_deungnok_beonho_result;

/**
 * The size of hanguk_jumin_deungnok_beonho_value::compact: longer than the compact form of any
 * valid value.
 */
#define HANGUK_JUMIN_DEUNGNOK_BEONHO_VALUE_CAPACITY 64

/**
 * A Resident Registration Number (RRN) (South Korea) that has passed
 * hanguk_jumin_deungnok_beonho_validate(), held in its compact form. Make one with
 * hanguk_jumin_deungnok_beonho_parse(); two spellings of one identifier give equal compact strings
 * (compare them with strcmp).
 */
typedef struct hanguk_jumin_deungnok_beonho_value {
    /** The compact form, NUL-terminated. */
    char compact[HANGUK_JUMIN_DEUNGNOK_BEONHO_VALUE_CAPACITY];
} hanguk_jumin_deungnok_beonho_value;

/**
 * Validates a Resident Registration Number (RRN) (South Korea). The value is first reduced to its
 * compact form (see hanguk_jumin_deungnok_beonho_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS.
 * @return HANGUK_JUMIN_DEUNGNOK_BEONHO_OK when every rule passes, otherwise the kind of the first
 *     rule broken.
 */
hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_validate(const char *value);

/**
 * True when hanguk_jumin_deungnok_beonho_validate() returns HANGUK_JUMIN_DEUNGNOK_BEONHO_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool hanguk_jumin_deungnok_beonho_is_valid(const char *value);

/**
 * As hanguk_jumin_deungnok_beonho_validate(), for a string given by its bytes and length rather
 * than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS.
 * @param length The number of bytes.
 */
hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_validate_n(const char *value, size_t length);

/**
 * True when hanguk_jumin_deungnok_beonho_validate_n() returns HANGUK_JUMIN_DEUNGNOK_BEONHO_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool hanguk_jumin_deungnok_beonho_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t hanguk_jumin_deungnok_beonho_compact(const char *value, char *out, size_t out_size);

/**
 * As hanguk_jumin_deungnok_beonho_compact(), for a string given by its bytes and length rather than
 * NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t hanguk_jumin_deungnok_beonho_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as hanguk_jumin_deungnok_beonho_validate() does and, when it is valid, keeps
 * its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS).
 * @param out   Receives the compact form when the result is HANGUK_JUMIN_DEUNGNOK_BEONHO_OK, and
 *              the empty string
 *              otherwise; NULL is rejected as HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS.
 * @return The same result as hanguk_jumin_deungnok_beonho_validate().
 */
hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_parse(const char *value, hanguk_jumin_deungnok_beonho_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for HANGUK_JUMIN_DEUNGNOK_BEONHO_OK). It never contains any part
 * of the input.
 *
 * @param result A hanguk_jumin_deungnok_beonho_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *hanguk_jumin_deungnok_beonho_describe(hanguk_jumin_deungnok_beonho_result result);

#ifdef __cplusplus
}
#endif

#endif /* HANGUK_JUMIN_DEUNGNOK_BEONHO_H */
