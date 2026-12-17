/**
 * @file argentina_codigo_unico_de_identificacion_laboral.h
 * @brief Validate the Unique Labour Identification Code (CUIL) of Argentina (Código Único de
 *     Identificación Laboral (CUIL)).
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS: a character outside the
 *   identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a
 *   symbol.
 * - ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH: too few or too many characters once
 *   separators are removed.
 * - ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE: a rule of the scheme is broken,
 *   such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial
 *   that is never issued.
 * - ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM: the check digit or check letter does
 *   not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate argentina-codigo-unico-de-identificacion-laboral:
 * same rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_H
#define ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK, or why the
 * identifier failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with
 * argentina_codigo_unico_de_identificacion_laboral_describe(); the description never contains any
 * part of the input, so it is safe to log.
 */
typedef enum argentina_codigo_unico_de_identificacion_laboral_result {
    /** Every rule passes: the value is well formed. */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE = 5,
} argentina_codigo_unico_de_identificacion_laboral_result;

/**
 * The size of argentina_codigo_unico_de_identificacion_laboral_value::compact: longer than the
 * compact form of any valid value.
 */
#define ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_VALUE_CAPACITY 64

/**
 * A Unique Labour Identification Code (CUIL) (Argentina) that has passed
 * argentina_codigo_unico_de_identificacion_laboral_validate(), held in its compact form. Make one
 * with argentina_codigo_unico_de_identificacion_laboral_parse(); two spellings of one identifier
 * give equal compact strings (compare them with strcmp).
 */
typedef struct argentina_codigo_unico_de_identificacion_laboral_value {
    /** The compact form, NUL-terminated. */
    char compact[ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_VALUE_CAPACITY];
} argentina_codigo_unico_de_identificacion_laboral_value;

/**
 * Validates a Unique Labour Identification Code (CUIL) (Argentina). The value is first reduced to
 * its compact form (see argentina_codigo_unico_de_identificacion_laboral_compact()); the rules then
 * run in order and the first one broken is returned. A passing value is well formed; it is not
 * proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS.
 * @return ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK when every rule passes, otherwise the
 *     kind of the first rule broken.
 */
argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_validate(const char *value);

/**
 * True when argentina_codigo_unico_de_identificacion_laboral_validate() returns
 * ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool argentina_codigo_unico_de_identificacion_laboral_is_valid(const char *value);

/**
 * As argentina_codigo_unico_de_identificacion_laboral_validate(), for a string given by its bytes
 * and length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS.
 * @param length The number of bytes.
 */
argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_validate_n(const char *value, size_t length);

/**
 * True when argentina_codigo_unico_de_identificacion_laboral_validate_n() returns
 * ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool argentina_codigo_unico_de_identificacion_laboral_is_valid_n(const char *value, size_t length);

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
size_t argentina_codigo_unico_de_identificacion_laboral_compact(const char *value, char *out, size_t out_size);

/**
 * As argentina_codigo_unico_de_identificacion_laboral_compact(), for a string given by its bytes
 * and length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t argentina_codigo_unico_de_identificacion_laboral_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as argentina_codigo_unico_de_identificacion_laboral_validate() does and, when
 * it is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK, and the empty string
 * otherwise; NULL is rejected as ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS.
 * @return The same result as argentina_codigo_unico_de_identificacion_laboral_validate().
 */
argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_parse(const char *value, argentina_codigo_unico_de_identificacion_laboral_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK). It
 * never contains any part of the input.
 *
 * @param result A argentina_codigo_unico_de_identificacion_laboral_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *argentina_codigo_unico_de_identificacion_laboral_describe(argentina_codigo_unico_de_identificacion_laboral_result result);

#ifdef __cplusplus
}
#endif

#endif /* ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_H */
