/**
 * @file latvija_personas_kods.h
 * @brief Validate the Personal Code of Latvia (Personas kods).
 *
 * Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century
 * sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is
 * a check digit.
 *
 * Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older
 * code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial,
 * and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten
 * digits) modulo 11 modulo 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - LATVIJA_PERSONAS_KODS_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - LATVIJA_PERSONAS_KODS_LENGTH: too few or too many characters once separators are removed.
 * - LATVIJA_PERSONAS_KODS_STRUCTURE: a rule of the scheme is broken, such as an unassigned prefix,
 *   a reserved block, a region code that does not exist, or a serial that is never issued.
 * - LATVIJA_PERSONAS_KODS_DATE: the embedded date of birth is not a real calendar date.
 * - LATVIJA_PERSONAS_KODS_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate latvija-personas-kods: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef LATVIJA_PERSONAS_KODS_H
#define LATVIJA_PERSONAS_KODS_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: LATVIJA_PERSONAS_KODS_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with latvija_personas_kods_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum latvija_personas_kods_result {
    /** Every rule passes: the value is well formed. */
    LATVIJA_PERSONAS_KODS_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    LATVIJA_PERSONAS_KODS_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    LATVIJA_PERSONAS_KODS_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    LATVIJA_PERSONAS_KODS_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    LATVIJA_PERSONAS_KODS_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    LATVIJA_PERSONAS_KODS_STRUCTURE = 5,
} latvija_personas_kods_result;

/**
 * The size of latvija_personas_kods_value::compact: longer than the compact form of any valid
 * value.
 */
#define LATVIJA_PERSONAS_KODS_VALUE_CAPACITY 64

/**
 * A Personal Code (Latvia) that has passed latvija_personas_kods_validate(), held in its compact
 * form. Make one with latvija_personas_kods_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct latvija_personas_kods_value {
    /** The compact form, NUL-terminated. */
    char compact[LATVIJA_PERSONAS_KODS_VALUE_CAPACITY];
} latvija_personas_kods_value;

/**
 * Validates a Personal Code (Latvia). The value is first reduced to its compact form (see
 * latvija_personas_kods_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              LATVIJA_PERSONAS_KODS_CHARACTERS.
 * @return LATVIJA_PERSONAS_KODS_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
latvija_personas_kods_result latvija_personas_kods_validate(const char *value);

/**
 * True when latvija_personas_kods_validate() returns LATVIJA_PERSONAS_KODS_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool latvija_personas_kods_is_valid(const char *value);

/**
 * As latvija_personas_kods_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as LATVIJA_PERSONAS_KODS_CHARACTERS.
 * @param length The number of bytes.
 */
latvija_personas_kods_result latvija_personas_kods_validate_n(const char *value, size_t length);

/**
 * True when latvija_personas_kods_validate_n() returns LATVIJA_PERSONAS_KODS_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool latvija_personas_kods_is_valid_n(const char *value, size_t length);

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
size_t latvija_personas_kods_compact(const char *value, char *out, size_t out_size);

/**
 * As latvija_personas_kods_compact(), for a string given by its bytes and length rather than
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
size_t latvija_personas_kods_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as latvija_personas_kods_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as LATVIJA_PERSONAS_KODS_CHARACTERS).
 * @param out   Receives the compact form when the result is LATVIJA_PERSONAS_KODS_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as LATVIJA_PERSONAS_KODS_CHARACTERS.
 * @return The same result as latvija_personas_kods_validate().
 */
latvija_personas_kods_result latvija_personas_kods_parse(const char *value, latvija_personas_kods_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for LATVIJA_PERSONAS_KODS_OK). It never contains any part of the
 * input.
 *
 * @param result A latvija_personas_kods_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *latvija_personas_kods_describe(latvija_personas_kods_result result);

#ifdef __cplusplus
}
#endif

#endif /* LATVIJA_PERSONAS_KODS_H */
