/**
 * @file senegal_carte_d_identite_biometrique_cedeao.h
 * @brief Validate the ECOWAS Biometric Identity Card Number of Senegal (Numéro de la carte
 *     d'identité biométrique CEDEAO).
 *
 * Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code,
 * the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not
 * published.
 *
 * Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2
 * female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check
 * digit whose algorithm is not published.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH: too few or too many characters once
 *   separators are removed.
 * - SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE: a rule of the scheme is broken, such as
 *   an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE: the embedded date of birth is not a real
 *   calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate senegal-carte-d-identite-biometrique-cedeao: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_H
#define SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with senegal_carte_d_identite_biometrique_cedeao_describe();
 * the description never contains any part of the input, so it is safe to log.
 */
typedef enum senegal_carte_d_identite_biometrique_cedeao_result {
    /** Every rule passes: the value is well formed. */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE = 5,
} senegal_carte_d_identite_biometrique_cedeao_result;

/**
 * The size of senegal_carte_d_identite_biometrique_cedeao_value::compact: longer than the compact
 * form of any valid value.
 */
#define SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_VALUE_CAPACITY 64

/**
 * A ECOWAS Biometric Identity Card Number (Senegal) that has passed
 * senegal_carte_d_identite_biometrique_cedeao_validate(), held in its compact form. Make one with
 * senegal_carte_d_identite_biometrique_cedeao_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct senegal_carte_d_identite_biometrique_cedeao_value {
    /** The compact form, NUL-terminated. */
    char compact[SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_VALUE_CAPACITY];
} senegal_carte_d_identite_biometrique_cedeao_value;

/**
 * Validates a ECOWAS Biometric Identity Card Number (Senegal). The value is first reduced to its
 * compact form (see senegal_carte_d_identite_biometrique_cedeao_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS.
 * @return SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK when every rule passes, otherwise the kind
 *     of the first rule broken.
 */
senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_validate(const char *value);

/**
 * True when senegal_carte_d_identite_biometrique_cedeao_validate() returns
 * SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool senegal_carte_d_identite_biometrique_cedeao_is_valid(const char *value);

/**
 * As senegal_carte_d_identite_biometrique_cedeao_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS.
 * @param length The number of bytes.
 */
senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_validate_n(const char *value, size_t length);

/**
 * True when senegal_carte_d_identite_biometrique_cedeao_validate_n() returns
 * SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool senegal_carte_d_identite_biometrique_cedeao_is_valid_n(const char *value, size_t length);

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
size_t senegal_carte_d_identite_biometrique_cedeao_compact(const char *value, char *out, size_t out_size);

/**
 * As senegal_carte_d_identite_biometrique_cedeao_compact(), for a string given by its bytes and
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
size_t senegal_carte_d_identite_biometrique_cedeao_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as senegal_carte_d_identite_biometrique_cedeao_validate() does and, when it
 * is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK, and the empty string
 * otherwise; NULL is rejected as SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS.
 * @return The same result as senegal_carte_d_identite_biometrique_cedeao_validate().
 */
senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_parse(const char *value, senegal_carte_d_identite_biometrique_cedeao_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK). It never
 * contains any part of the input.
 *
 * @param result A senegal_carte_d_identite_biometrique_cedeao_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *senegal_carte_d_identite_biometrique_cedeao_describe(senegal_carte_d_identite_biometrique_cedeao_result result);

#ifdef __cplusplus
}
#endif

#endif /* SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_H */
