/**
 * @file ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h
 * @brief Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan
 *     (Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR)).
 *
 * Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
 * from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
 * district, a three-digit sequence and a final check digit. The check-digit formula is not
 * published, so check the length, the digits and the first digit's range.
 *
 * Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth,
 * the issuing district, a sequence and a check digit. The check-digit formula is not published, so
 * the length, the digits and the first digit's range are checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS: a character outside
 *   the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a
 *   symbol.
 * - OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH: too few or too many
 *   characters once separators are removed.
 * - OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE: a rule of the scheme is
 *   broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a
 *   serial that is never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate
 * ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami: same rules, same error kinds, same
 * worked examples. The contract is in spec/index.md.
 */
#ifndef OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_H
#define OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK, or why
 * the identifier failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with
 * ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result {
    /** Every rule passes: the value is well formed. */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE = 5,
} ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result;

/**
 * The size of ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value::compact: longer
 * than the compact form of any valid value.
 */
#define OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_VALUE_CAPACITY 64

/**
 * A Personal Identification Number of an Individual (PINFL) (Uzbekistan) that has passed
 * ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(), held in its compact
 * form. Make one with ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_parse(); two
 * spellings of one identifier give equal compact strings (compare them with strcmp).
 */
typedef struct ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value {
    /** The compact form, NUL-terminated. */
    char compact[OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_VALUE_CAPACITY];
} ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value;

/**
 * Validates a Personal Identification Number of an Individual (PINFL) (Uzbekistan). The value is
 * first reduced to its compact form (see
 * ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS.
 * @return OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK when every rule passes,
 *     otherwise the kind of the first rule broken.
 */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(const char *value);

/**
 * True when ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate() returns
 * OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid(const char *value);

/**
 * As ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(), for a string given by
 * its bytes and length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS.
 * @param length The number of bytes.
 */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate_n(const char *value, size_t length);

/**
 * True when ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate_n() returns
 * OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid_n(const char *value, size_t length);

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
size_t ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact(const char *value, char *out, size_t out_size);

/**
 * As ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact(), for a string given by
 * its bytes and length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate()
 * does and, when it is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK, and the empty
 *              string
 * otherwise; NULL is rejected as
 * OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS.
 * @return The same result as
 *     ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate().
 */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_parse(const char *value, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for
 * OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK). It never contains any part of
 * the input.
 *
 * @param result A ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_describe(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result result);

#ifdef __cplusplus
}
#endif

#endif /* OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_H */
