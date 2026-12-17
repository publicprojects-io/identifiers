/**
 * @file peru_documento_nacional_de_identidad.h
 * @brief Validate the National Identity Document (DNI) of Peru (Documento Nacional de Identidad
 *     (DNI)).
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH: too few or too many characters once separators are
 *   removed.
 * - PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM: the check digit or check letter does not match
 *   the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate peru-documento-nacional-de-identidad: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_H
#define PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with peru_documento_nacional_de_identidad_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum peru_documento_nacional_de_identidad_result {
    /** Every rule passes: the value is well formed. */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_STRUCTURE = 5,
} peru_documento_nacional_de_identidad_result;

/**
 * The size of peru_documento_nacional_de_identidad_value::compact: longer than the compact form of
 * any valid value.
 */
#define PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_VALUE_CAPACITY 64

/**
 * A National Identity Document (DNI) (Peru) that has passed
 * peru_documento_nacional_de_identidad_validate(), held in its compact form. Make one with
 * peru_documento_nacional_de_identidad_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct peru_documento_nacional_de_identidad_value {
    /** The compact form, NUL-terminated. */
    char compact[PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_VALUE_CAPACITY];
} peru_documento_nacional_de_identidad_value;

/**
 * Validates a National Identity Document (DNI) (Peru). The value is first reduced to its compact
 * form (see peru_documento_nacional_de_identidad_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS.
 * @return PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate(const char *value);

/**
 * True when peru_documento_nacional_de_identidad_validate() returns
 * PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool peru_documento_nacional_de_identidad_is_valid(const char *value);

/**
 * As peru_documento_nacional_de_identidad_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS.
 * @param length The number of bytes.
 */
peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate_n(const char *value, size_t length);

/**
 * True when peru_documento_nacional_de_identidad_validate_n() returns
 * PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool peru_documento_nacional_de_identidad_is_valid_n(const char *value, size_t length);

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
size_t peru_documento_nacional_de_identidad_compact(const char *value, char *out, size_t out_size);

/**
 * As peru_documento_nacional_de_identidad_compact(), for a string given by its bytes and length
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
size_t peru_documento_nacional_de_identidad_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as peru_documento_nacional_de_identidad_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK, and the empty string
 *              otherwise; NULL is rejected as PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS.
 * @return The same result as peru_documento_nacional_de_identidad_validate().
 */
peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_parse(const char *value, peru_documento_nacional_de_identidad_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK). It never contains
 * any part of the input.
 *
 * @param result A peru_documento_nacional_de_identidad_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *peru_documento_nacional_de_identidad_describe(peru_documento_nacional_de_identidad_result result);

#ifdef __cplusplus
}
#endif

#endif /* PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_H */
