/**
 * @file guatemala_codigo_unico_de_identificacion.h
 * @brief Validate the Unique Identification Code (CUI) of Guatemala (Código Único de Identificación
 *     (CUI)).
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and
 * a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
 * department and the municipality are checked, not the check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH: too few or too many characters once separators
 *   are removed.
 * - GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate guatemala-codigo-unico-de-identificacion: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_H
#define GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with guatemala_codigo_unico_de_identificacion_describe();
 * the description never contains any part of the input, so it is safe to log.
 */
typedef enum guatemala_codigo_unico_de_identificacion_result {
    /** Every rule passes: the value is well formed. */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE = 5,
} guatemala_codigo_unico_de_identificacion_result;

/**
 * The size of guatemala_codigo_unico_de_identificacion_value::compact: longer than the compact form
 * of any valid value.
 */
#define GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_VALUE_CAPACITY 64

/**
 * A Unique Identification Code (CUI) (Guatemala) that has passed
 * guatemala_codigo_unico_de_identificacion_validate(), held in its compact form. Make one with
 * guatemala_codigo_unico_de_identificacion_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct guatemala_codigo_unico_de_identificacion_value {
    /** The compact form, NUL-terminated. */
    char compact[GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_VALUE_CAPACITY];
} guatemala_codigo_unico_de_identificacion_value;

/**
 * Validates a Unique Identification Code (CUI) (Guatemala). The value is first reduced to its
 * compact form (see guatemala_codigo_unico_de_identificacion_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS.
 * @return GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK when every rule passes, otherwise the kind of
 *     the first rule broken.
 */
guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate(const char *value);

/**
 * True when guatemala_codigo_unico_de_identificacion_validate() returns
 * GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool guatemala_codigo_unico_de_identificacion_is_valid(const char *value);

/**
 * As guatemala_codigo_unico_de_identificacion_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS.
 * @param length The number of bytes.
 */
guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate_n(const char *value, size_t length);

/**
 * True when guatemala_codigo_unico_de_identificacion_validate_n() returns
 * GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool guatemala_codigo_unico_de_identificacion_is_valid_n(const char *value, size_t length);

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
size_t guatemala_codigo_unico_de_identificacion_compact(const char *value, char *out, size_t out_size);

/**
 * As guatemala_codigo_unico_de_identificacion_compact(), for a string given by its bytes and length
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
size_t guatemala_codigo_unico_de_identificacion_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as guatemala_codigo_unico_de_identificacion_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK, and the empty string
 *              otherwise; NULL is rejected as GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS.
 * @return The same result as guatemala_codigo_unico_de_identificacion_validate().
 */
guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_parse(const char *value, guatemala_codigo_unico_de_identificacion_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK). It never
 * contains any part of the input.
 *
 * @param result A guatemala_codigo_unico_de_identificacion_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *guatemala_codigo_unico_de_identificacion_describe(guatemala_codigo_unico_de_identificacion_result result);

#ifdef __cplusplus
}
#endif

#endif /* GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_H */
