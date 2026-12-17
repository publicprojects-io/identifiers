/**
 * @file luxembourg_matricule.h
 * @brief Validate the National Identification Number (Matricule) of Luxembourg (Numéro
 *     d'Identification Nationale (Matricule)).
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - LUXEMBOURG_MATRICULE_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - LUXEMBOURG_MATRICULE_LENGTH: too few or too many characters once separators are removed.
 * - LUXEMBOURG_MATRICULE_DATE: the embedded date of birth is not a real calendar date.
 * - LUXEMBOURG_MATRICULE_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate luxembourg-matricule: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef LUXEMBOURG_MATRICULE_H
#define LUXEMBOURG_MATRICULE_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: LUXEMBOURG_MATRICULE_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with luxembourg_matricule_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum luxembourg_matricule_result {
    /** Every rule passes: the value is well formed. */
    LUXEMBOURG_MATRICULE_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    LUXEMBOURG_MATRICULE_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    LUXEMBOURG_MATRICULE_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    LUXEMBOURG_MATRICULE_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    LUXEMBOURG_MATRICULE_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    LUXEMBOURG_MATRICULE_STRUCTURE = 5,
} luxembourg_matricule_result;

/**
 * The size of luxembourg_matricule_value::compact: longer than the compact form of any valid value.
 */
#define LUXEMBOURG_MATRICULE_VALUE_CAPACITY 64

/**
 * A National Identification Number (Matricule) (Luxembourg) that has passed
 * luxembourg_matricule_validate(), held in its compact form. Make one with
 * luxembourg_matricule_parse(); two spellings of one identifier give equal compact strings (compare
 * them with strcmp).
 */
typedef struct luxembourg_matricule_value {
    /** The compact form, NUL-terminated. */
    char compact[LUXEMBOURG_MATRICULE_VALUE_CAPACITY];
} luxembourg_matricule_value;

/**
 * Validates a National Identification Number (Matricule) (Luxembourg). The value is first reduced
 * to its compact form (see luxembourg_matricule_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              LUXEMBOURG_MATRICULE_CHARACTERS.
 * @return LUXEMBOURG_MATRICULE_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
luxembourg_matricule_result luxembourg_matricule_validate(const char *value);

/**
 * True when luxembourg_matricule_validate() returns LUXEMBOURG_MATRICULE_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool luxembourg_matricule_is_valid(const char *value);

/**
 * As luxembourg_matricule_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as LUXEMBOURG_MATRICULE_CHARACTERS.
 * @param length The number of bytes.
 */
luxembourg_matricule_result luxembourg_matricule_validate_n(const char *value, size_t length);

/**
 * True when luxembourg_matricule_validate_n() returns LUXEMBOURG_MATRICULE_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool luxembourg_matricule_is_valid_n(const char *value, size_t length);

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
size_t luxembourg_matricule_compact(const char *value, char *out, size_t out_size);

/**
 * As luxembourg_matricule_compact(), for a string given by its bytes and length rather than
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
size_t luxembourg_matricule_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as luxembourg_matricule_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as LUXEMBOURG_MATRICULE_CHARACTERS).
 * @param out   Receives the compact form when the result is LUXEMBOURG_MATRICULE_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as LUXEMBOURG_MATRICULE_CHARACTERS.
 * @return The same result as luxembourg_matricule_validate().
 */
luxembourg_matricule_result luxembourg_matricule_parse(const char *value, luxembourg_matricule_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for LUXEMBOURG_MATRICULE_OK). It never contains any part of the
 * input.
 *
 * @param result A luxembourg_matricule_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *luxembourg_matricule_describe(luxembourg_matricule_result result);

#ifdef __cplusplus
}
#endif

#endif /* LUXEMBOURG_MATRICULE_H */
