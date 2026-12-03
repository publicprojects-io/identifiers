/**
 * @file ecuador_cedula_de_identidad.h
 * @brief Validate the Identity Card Number of Ecuador (Cédula de Identidad).
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
 * 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS: a character outside the identifier's alphabet, such as
 *   a letter where only digits belong, a lower-case letter, or a symbol.
 * - ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH: too few or too many characters once separators are removed.
 * - ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE: a rule of the scheme is broken, such as an unassigned
 *   prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM: the check digit or check letter does not match the rest
 *   of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate ecuador-cedula-de-identidad: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ECUADOR_CEDULA_DE_IDENTIDAD_H
#define ECUADOR_CEDULA_DE_IDENTIDAD_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ECUADOR_CEDULA_DE_IDENTIDAD_OK, or why the identifier failed (which
 * rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with ecuador_cedula_de_identidad_describe(); the description
 * never contains any part of the input, so it is safe to log.
 */
typedef enum ecuador_cedula_de_identidad_result {
    /** Every rule passes: the value is well formed. */
    ECUADOR_CEDULA_DE_IDENTIDAD_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    ECUADOR_CEDULA_DE_IDENTIDAD_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE = 5,
} ecuador_cedula_de_identidad_result;

/**
 * The size of ecuador_cedula_de_identidad_value::compact: longer than the compact form of any valid
 * value.
 */
#define ECUADOR_CEDULA_DE_IDENTIDAD_VALUE_CAPACITY 64

/**
 * A Identity Card Number (Ecuador) that has passed ecuador_cedula_de_identidad_validate(), held in
 * its compact form. Make one with ecuador_cedula_de_identidad_parse(); two spellings of one
 * identifier give equal compact strings (compare them with strcmp).
 */
typedef struct ecuador_cedula_de_identidad_value {
    /** The compact form, NUL-terminated. */
    char compact[ECUADOR_CEDULA_DE_IDENTIDAD_VALUE_CAPACITY];
} ecuador_cedula_de_identidad_value;

/**
 * Validates a Identity Card Number (Ecuador). The value is first reduced to its compact form (see
 * ecuador_cedula_de_identidad_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS.
 * @return ECUADOR_CEDULA_DE_IDENTIDAD_OK when every rule passes, otherwise the kind of the first
 *     rule broken.
 */
ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate(const char *value);

/**
 * True when ecuador_cedula_de_identidad_validate() returns ECUADOR_CEDULA_DE_IDENTIDAD_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool ecuador_cedula_de_identidad_is_valid(const char *value);

/**
 * As ecuador_cedula_de_identidad_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS.
 * @param length The number of bytes.
 */
ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate_n(const char *value, size_t length);

/**
 * True when ecuador_cedula_de_identidad_validate_n() returns ECUADOR_CEDULA_DE_IDENTIDAD_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool ecuador_cedula_de_identidad_is_valid_n(const char *value, size_t length);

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
size_t ecuador_cedula_de_identidad_compact(const char *value, char *out, size_t out_size);

/**
 * As ecuador_cedula_de_identidad_compact(), for a string given by its bytes and length rather than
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
size_t ecuador_cedula_de_identidad_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as ecuador_cedula_de_identidad_validate() does and, when it is valid, keeps
 * its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS).
 * @param out   Receives the compact form when the result is ECUADOR_CEDULA_DE_IDENTIDAD_OK, and the
 *              empty string
 *              otherwise; NULL is rejected as ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS.
 * @return The same result as ecuador_cedula_de_identidad_validate().
 */
ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_parse(const char *value, ecuador_cedula_de_identidad_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ECUADOR_CEDULA_DE_IDENTIDAD_OK). It never contains any part
 * of the input.
 *
 * @param result A ecuador_cedula_de_identidad_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *ecuador_cedula_de_identidad_describe(ecuador_cedula_de_identidad_result result);

#ifdef __cplusplus
}
#endif

#endif /* ECUADOR_CEDULA_DE_IDENTIDAD_H */
