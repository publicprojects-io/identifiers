/**
 * @file espana_tarjeta_sanitaria_individual.h
 * @brief Validate the Individual Health Card (TSI) of Spain (Tarjeta Sanitaria Individual (TSI)).
 *
 * Individual health card issued by the autonomous regional health administrations and INGESA,
 * linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de
 * Salud) and valid throughout Spain's National Health System.
 *
 * Upper-case letters and digits. Each regional health service issues its own layout (the national
 * CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is
 * published, so only the characters and a length of 8 to 16 are checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH: too few or too many characters once separators are
 *   removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate espana-tarjeta-sanitaria-individual: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ESPANA_TARJETA_SANITARIA_INDIVIDUAL_H
#define ESPANA_TARJETA_SANITARIA_INDIVIDUAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with espana_tarjeta_sanitaria_individual_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum espana_tarjeta_sanitaria_individual_result {
    /** Every rule passes: the value is well formed. */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    ESPANA_TARJETA_SANITARIA_INDIVIDUAL_STRUCTURE = 5,
} espana_tarjeta_sanitaria_individual_result;

/**
 * The size of espana_tarjeta_sanitaria_individual_value::compact: longer than the compact form of
 * any valid value.
 */
#define ESPANA_TARJETA_SANITARIA_INDIVIDUAL_VALUE_CAPACITY 64

/**
 * A Individual Health Card (TSI) (Spain) that has passed
 * espana_tarjeta_sanitaria_individual_validate(), held in its compact form. Make one with
 * espana_tarjeta_sanitaria_individual_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct espana_tarjeta_sanitaria_individual_value {
    /** The compact form, NUL-terminated. */
    char compact[ESPANA_TARJETA_SANITARIA_INDIVIDUAL_VALUE_CAPACITY];
} espana_tarjeta_sanitaria_individual_value;

/**
 * Validates a Individual Health Card (TSI) (Spain). The value is first reduced to its compact form
 * (see espana_tarjeta_sanitaria_individual_compact()); the rules then run in order and the first
 * one broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS.
 * @return ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_validate(const char *value);

/**
 * True when espana_tarjeta_sanitaria_individual_validate() returns
 * ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool espana_tarjeta_sanitaria_individual_is_valid(const char *value);

/**
 * As espana_tarjeta_sanitaria_individual_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS.
 * @param length The number of bytes.
 */
espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_validate_n(const char *value, size_t length);

/**
 * True when espana_tarjeta_sanitaria_individual_validate_n() returns
 * ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool espana_tarjeta_sanitaria_individual_is_valid_n(const char *value, size_t length);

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
size_t espana_tarjeta_sanitaria_individual_compact(const char *value, char *out, size_t out_size);

/**
 * As espana_tarjeta_sanitaria_individual_compact(), for a string given by its bytes and length
 * rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t espana_tarjeta_sanitaria_individual_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as espana_tarjeta_sanitaria_individual_validate() does and, when it is valid,
 * keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS).
 * @param out   Receives the compact form when the result is ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK,
 *              and the empty string
 *              otherwise; NULL is rejected as ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS.
 * @return The same result as espana_tarjeta_sanitaria_individual_validate().
 */
espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_parse(const char *value, espana_tarjeta_sanitaria_individual_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK). It never contains
 * any part of the input.
 *
 * @param result A espana_tarjeta_sanitaria_individual_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *espana_tarjeta_sanitaria_individual_describe(espana_tarjeta_sanitaria_individual_result result);

#ifdef __cplusplus
}
#endif

#endif /* ESPANA_TARJETA_SANITARIA_INDIVIDUAL_H */
