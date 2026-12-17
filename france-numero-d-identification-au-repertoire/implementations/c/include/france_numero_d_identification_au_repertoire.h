/**
 * @file france_numero_d_identification_au_repertoire.h
 * @brief Validate the French Social Security Number (NIR) of France (Numéro d'Identification au
 *     Répertoire (NIR)).
 *
 * Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH: too few or too many characters once
 *   separators are removed.
 * - FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE: a rule of the scheme is broken, such as
 *   an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM: the check digit or check letter does not
 *   match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate france-numero-d-identification-au-repertoire: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_H
#define FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with
 * france_numero_d_identification_au_repertoire_describe(); the description never contains any part
 * of the input, so it is safe to log.
 */
typedef enum france_numero_d_identification_au_repertoire_result {
    /** Every rule passes: the value is well formed. */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE = 5,
} france_numero_d_identification_au_repertoire_result;

/**
 * The size of france_numero_d_identification_au_repertoire_value::compact: longer than the compact
 * form of any valid value.
 */
#define FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_VALUE_CAPACITY 64

/**
 * A French Social Security Number (NIR) (France) that has passed
 * france_numero_d_identification_au_repertoire_validate(), held in its compact form. Make one with
 * france_numero_d_identification_au_repertoire_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct france_numero_d_identification_au_repertoire_value {
    /** The compact form, NUL-terminated. */
    char compact[FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_VALUE_CAPACITY];
} france_numero_d_identification_au_repertoire_value;

/**
 * Validates a French Social Security Number (NIR) (France). The value is first reduced to its
 * compact form (see france_numero_d_identification_au_repertoire_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS.
 * @return FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK when every rule passes, otherwise the
 *     kind of the first rule broken.
 */
france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate(const char *value);

/**
 * True when france_numero_d_identification_au_repertoire_validate() returns
 * FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool france_numero_d_identification_au_repertoire_is_valid(const char *value);

/**
 * As france_numero_d_identification_au_repertoire_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS.
 * @param length The number of bytes.
 */
france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate_n(const char *value, size_t length);

/**
 * True when france_numero_d_identification_au_repertoire_validate_n() returns
 * FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool france_numero_d_identification_au_repertoire_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier as the validator reads it:
 * separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing
 * else is touched. It never fails: validation, not normalization, decides whether a value is
 * acceptable. Applying it twice gives the same result as applying it once.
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
size_t france_numero_d_identification_au_repertoire_compact(const char *value, char *out, size_t out_size);

/**
 * As france_numero_d_identification_au_repertoire_compact(), for a string given by its bytes and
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
size_t france_numero_d_identification_au_repertoire_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as france_numero_d_identification_au_repertoire_validate() does and, when it
 * is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK, and the empty string
 * otherwise; NULL is rejected as FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS.
 * @return The same result as france_numero_d_identification_au_repertoire_validate().
 */
france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_parse(const char *value, france_numero_d_identification_au_repertoire_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK). It never
 * contains any part of the input.
 *
 * @param result A france_numero_d_identification_au_repertoire_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *france_numero_d_identification_au_repertoire_describe(france_numero_d_identification_au_repertoire_result result);

#ifdef __cplusplus
}
#endif

#endif /* FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_H */
