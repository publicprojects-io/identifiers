/**
 * @file tuaisceart_eireann_health_and_care_number.h
 * @brief Validate the Health and Care (H&C) Number of Tuaisceart Eireann (Health and Care (H&C)
 *     Number).
 *
 * Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come
 * from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across
 * Health and Social Care Tuaisceart Eireann (HSCNI).
 *
 * Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A
 * remainder that would give check digit 10 is never issued, so it is invalid.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH: too few or too many characters once
 *   separators are removed.
 * - TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM: the check digit or check letter does not
 *   match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate tuaisceart-eireann-health-and-care-number: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_H
#define TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with tuaisceart_eireann_health_and_care_number_describe();
 * the description never contains any part of the input, so it is safe to log.
 */
typedef enum tuaisceart_eireann_health_and_care_number_result {
    /** Every rule passes: the value is well formed. */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_STRUCTURE = 5,
} tuaisceart_eireann_health_and_care_number_result;

/**
 * The size of tuaisceart_eireann_health_and_care_number_value::compact: longer than the compact
 * form of any valid value.
 */
#define TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_VALUE_CAPACITY 64

/**
 * A Health and Care (H&C) Number (Tuaisceart Eireann) that has passed
 * tuaisceart_eireann_health_and_care_number_validate(), held in its compact form. Make one with
 * tuaisceart_eireann_health_and_care_number_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct tuaisceart_eireann_health_and_care_number_value {
    /** The compact form, NUL-terminated. */
    char compact[TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_VALUE_CAPACITY];
} tuaisceart_eireann_health_and_care_number_value;

/**
 * Validates a Health and Care (H&C) Number (Tuaisceart Eireann). The value is first reduced to its
 * compact form (see tuaisceart_eireann_health_and_care_number_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS.
 * @return TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK when every rule passes, otherwise the kind
 *     of the first rule broken.
 */
tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_validate(const char *value);

/**
 * True when tuaisceart_eireann_health_and_care_number_validate() returns
 * TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool tuaisceart_eireann_health_and_care_number_is_valid(const char *value);

/**
 * As tuaisceart_eireann_health_and_care_number_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS.
 * @param length The number of bytes.
 */
tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_validate_n(const char *value, size_t length);

/**
 * True when tuaisceart_eireann_health_and_care_number_validate_n() returns
 * TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool tuaisceart_eireann_health_and_care_number_is_valid_n(const char *value, size_t length);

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
size_t tuaisceart_eireann_health_and_care_number_compact(const char *value, char *out, size_t out_size);

/**
 * As tuaisceart_eireann_health_and_care_number_compact(), for a string given by its bytes and
 * length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t tuaisceart_eireann_health_and_care_number_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as tuaisceart_eireann_health_and_care_number_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK, and the empty string
 *              otherwise; NULL is rejected as TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS.
 * @return The same result as tuaisceart_eireann_health_and_care_number_validate().
 */
tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_parse(const char *value, tuaisceart_eireann_health_and_care_number_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK). It never
 * contains any part of the input.
 *
 * @param result A tuaisceart_eireann_health_and_care_number_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *tuaisceart_eireann_health_and_care_number_describe(tuaisceart_eireann_health_and_care_number_result result);

#ifdef __cplusplus
}
#endif

#endif /* TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_H */
