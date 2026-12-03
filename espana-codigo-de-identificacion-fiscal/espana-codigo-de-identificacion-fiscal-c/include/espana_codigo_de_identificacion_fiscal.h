/**
 * @file espana_codigo_de_identificacion_fiscal.h
 * @brief Validate the Tax Identification Number of Spain (Código de Identificación Fiscal (CIF) /
 *     Número de Identificación Fiscal (NIF)).
 *
 * Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used).
 * Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE
 * (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF
 * designates natural persons.
 *
 * Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
 * the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have
 * other shapes and are not covered.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH: too few or too many characters once separators
 *   are removed.
 * - ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM: the check digit or check letter does not match
 *   the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate espana-codigo-de-identificacion-fiscal: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_H
#define ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with espana_codigo_de_identificacion_fiscal_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum espana_codigo_de_identificacion_fiscal_result {
    /** Every rule passes: the value is well formed. */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE = 5,
} espana_codigo_de_identificacion_fiscal_result;

/**
 * The size of espana_codigo_de_identificacion_fiscal_value::compact: longer than the compact form
 * of any valid value.
 */
#define ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_VALUE_CAPACITY 64

/**
 * A Tax Identification Number (Spain) that has passed
 * espana_codigo_de_identificacion_fiscal_validate(), held in its compact form. Make one with
 * espana_codigo_de_identificacion_fiscal_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct espana_codigo_de_identificacion_fiscal_value {
    /** The compact form, NUL-terminated. */
    char compact[ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_VALUE_CAPACITY];
} espana_codigo_de_identificacion_fiscal_value;

/**
 * Validates a Tax Identification Number (Spain). The value is first reduced to its compact form
 * (see espana_codigo_de_identificacion_fiscal_compact()); the rules then run in order and the first
 * one broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS.
 * @return ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK when every rule passes, otherwise the kind of
 *     the first rule broken.
 */
espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate(const char *value);

/**
 * True when espana_codigo_de_identificacion_fiscal_validate() returns
 * ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool espana_codigo_de_identificacion_fiscal_is_valid(const char *value);

/**
 * As espana_codigo_de_identificacion_fiscal_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS.
 * @param length The number of bytes.
 */
espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate_n(const char *value, size_t length);

/**
 * True when espana_codigo_de_identificacion_fiscal_validate_n() returns
 * ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool espana_codigo_de_identificacion_fiscal_is_valid_n(const char *value, size_t length);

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
size_t espana_codigo_de_identificacion_fiscal_compact(const char *value, char *out, size_t out_size);

/**
 * As espana_codigo_de_identificacion_fiscal_compact(), for a string given by its bytes and length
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
size_t espana_codigo_de_identificacion_fiscal_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as espana_codigo_de_identificacion_fiscal_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK, and the empty string
 *              otherwise; NULL is rejected as ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS.
 * @return The same result as espana_codigo_de_identificacion_fiscal_validate().
 */
espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_parse(const char *value, espana_codigo_de_identificacion_fiscal_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK). It never contains
 * any part of the input.
 *
 * @param result A espana_codigo_de_identificacion_fiscal_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *espana_codigo_de_identificacion_fiscal_describe(espana_codigo_de_identificacion_fiscal_result result);

#ifdef __cplusplus
}
#endif

#endif /* ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_H */
