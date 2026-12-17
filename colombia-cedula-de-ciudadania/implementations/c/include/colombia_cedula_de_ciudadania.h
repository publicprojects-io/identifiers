/**
 * @file colombia_cedula_de_ciudadania.h
 * @brief Validate the Citizenship Card Number of Colombia (Cédula de Ciudadanía).
 *
 * Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards
 * carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.
 *
 * Six to ten digits, usually written with dots as thousands separators. There is no check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS: a character outside the identifier's alphabet, such
 *   as a letter where only digits belong, a lower-case letter, or a symbol.
 * - COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH: too few or too many characters once separators are
 *   removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate colombia-cedula-de-ciudadania: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef COLOMBIA_CEDULA_DE_CIUDADANIA_H
#define COLOMBIA_CEDULA_DE_CIUDADANIA_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: COLOMBIA_CEDULA_DE_CIUDADANIA_OK, or why the identifier failed (which
 * rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with colombia_cedula_de_ciudadania_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum colombia_cedula_de_ciudadania_result {
    /** Every rule passes: the value is well formed. */
    COLOMBIA_CEDULA_DE_CIUDADANIA_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    COLOMBIA_CEDULA_DE_CIUDADANIA_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    COLOMBIA_CEDULA_DE_CIUDADANIA_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    COLOMBIA_CEDULA_DE_CIUDADANIA_STRUCTURE = 5,
} colombia_cedula_de_ciudadania_result;

/**
 * The size of colombia_cedula_de_ciudadania_value::compact: longer than the compact form of any
 * valid value.
 */
#define COLOMBIA_CEDULA_DE_CIUDADANIA_VALUE_CAPACITY 64

/**
 * A Citizenship Card Number (Colombia) that has passed colombia_cedula_de_ciudadania_validate(),
 * held in its compact form. Make one with colombia_cedula_de_ciudadania_parse(); two spellings of
 * one identifier give equal compact strings (compare them with strcmp).
 */
typedef struct colombia_cedula_de_ciudadania_value {
    /** The compact form, NUL-terminated. */
    char compact[COLOMBIA_CEDULA_DE_CIUDADANIA_VALUE_CAPACITY];
} colombia_cedula_de_ciudadania_value;

/**
 * Validates a Citizenship Card Number (Colombia). The value is first reduced to its compact form
 * (see colombia_cedula_de_ciudadania_compact()); the rules then run in order and the first one
 * broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS.
 * @return COLOMBIA_CEDULA_DE_CIUDADANIA_OK when every rule passes, otherwise the kind of the first
 *     rule broken.
 */
colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_validate(const char *value);

/**
 * True when colombia_cedula_de_ciudadania_validate() returns COLOMBIA_CEDULA_DE_CIUDADANIA_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool colombia_cedula_de_ciudadania_is_valid(const char *value);

/**
 * As colombia_cedula_de_ciudadania_validate(), for a string given by its bytes and length rather
 * than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS.
 * @param length The number of bytes.
 */
colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_validate_n(const char *value, size_t length);

/**
 * True when colombia_cedula_de_ciudadania_validate_n() returns COLOMBIA_CEDULA_DE_CIUDADANIA_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool colombia_cedula_de_ciudadania_is_valid_n(const char *value, size_t length);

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
size_t colombia_cedula_de_ciudadania_compact(const char *value, char *out, size_t out_size);

/**
 * As colombia_cedula_de_ciudadania_compact(), for a string given by its bytes and length rather
 * than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t colombia_cedula_de_ciudadania_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as colombia_cedula_de_ciudadania_validate() does and, when it is valid, keeps
 * its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS).
 * @param out   Receives the compact form when the result is COLOMBIA_CEDULA_DE_CIUDADANIA_OK, and
 *              the empty string
 *              otherwise; NULL is rejected as COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS.
 * @return The same result as colombia_cedula_de_ciudadania_validate().
 */
colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_parse(const char *value, colombia_cedula_de_ciudadania_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for COLOMBIA_CEDULA_DE_CIUDADANIA_OK). It never contains any part
 * of the input.
 *
 * @param result A colombia_cedula_de_ciudadania_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *colombia_cedula_de_ciudadania_describe(colombia_cedula_de_ciudadania_result result);

#ifdef __cplusplus
}
#endif

#endif /* COLOMBIA_CEDULA_DE_CIUDADANIA_H */
