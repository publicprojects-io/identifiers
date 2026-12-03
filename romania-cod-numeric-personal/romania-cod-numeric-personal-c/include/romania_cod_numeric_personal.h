/**
 * @file romania_cod_numeric_personal.h
 * @brief Validate the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).
 *
 * Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
 * 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
 * 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
 * non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
 * check digit computed by weighted multiplication with the constant 279146358279 modulo 11
 * (remainder 10 maps to 1).
 *
 * Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and
 * a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's
 * century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a
 * foreign resident's (7, 8, 9) is not encoded.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS: a character outside the identifier's alphabet, such as
 *   a letter where only digits belong, a lower-case letter, or a symbol.
 * - ROMANIA_COD_NUMERIC_PERSONAL_LENGTH: too few or too many characters once separators are
 *   removed.
 * - ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE: a rule of the scheme is broken, such as an unassigned
 *   prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - ROMANIA_COD_NUMERIC_PERSONAL_DATE: the embedded date of birth is not a real calendar date.
 * - ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM: the check digit or check letter does not match the rest
 *   of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate romania-cod-numeric-personal: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef ROMANIA_COD_NUMERIC_PERSONAL_H
#define ROMANIA_COD_NUMERIC_PERSONAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ROMANIA_COD_NUMERIC_PERSONAL_OK, or why the identifier failed (which
 * rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with romania_cod_numeric_personal_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum romania_cod_numeric_personal_result {
    /** Every rule passes: the value is well formed. */
    ROMANIA_COD_NUMERIC_PERSONAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ROMANIA_COD_NUMERIC_PERSONAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    ROMANIA_COD_NUMERIC_PERSONAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE = 5,
} romania_cod_numeric_personal_result;

/**
 * The size of romania_cod_numeric_personal_value::compact: longer than the compact form of any
 * valid value.
 */
#define ROMANIA_COD_NUMERIC_PERSONAL_VALUE_CAPACITY 64

/**
 * A Personal Numerical Code (CNP) (Romania) that has passed
 * romania_cod_numeric_personal_validate(), held in its compact form. Make one with
 * romania_cod_numeric_personal_parse(); two spellings of one identifier give equal compact strings
 * (compare them with strcmp).
 */
typedef struct romania_cod_numeric_personal_value {
    /** The compact form, NUL-terminated. */
    char compact[ROMANIA_COD_NUMERIC_PERSONAL_VALUE_CAPACITY];
} romania_cod_numeric_personal_value;

/**
 * Validates a Personal Numerical Code (CNP) (Romania). The value is first reduced to its compact
 * form (see romania_cod_numeric_personal_compact()); the rules then run in order and the first one
 * broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS.
 * @return ROMANIA_COD_NUMERIC_PERSONAL_OK when every rule passes, otherwise the kind of the first
 *     rule broken.
 */
romania_cod_numeric_personal_result romania_cod_numeric_personal_validate(const char *value);

/**
 * True when romania_cod_numeric_personal_validate() returns ROMANIA_COD_NUMERIC_PERSONAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool romania_cod_numeric_personal_is_valid(const char *value);

/**
 * As romania_cod_numeric_personal_validate(), for a string given by its bytes and length rather
 * than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS.
 * @param length The number of bytes.
 */
romania_cod_numeric_personal_result romania_cod_numeric_personal_validate_n(const char *value, size_t length);

/**
 * True when romania_cod_numeric_personal_validate_n() returns ROMANIA_COD_NUMERIC_PERSONAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool romania_cod_numeric_personal_is_valid_n(const char *value, size_t length);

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
size_t romania_cod_numeric_personal_compact(const char *value, char *out, size_t out_size);

/**
 * As romania_cod_numeric_personal_compact(), for a string given by its bytes and length rather than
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
size_t romania_cod_numeric_personal_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as romania_cod_numeric_personal_validate() does and, when it is valid, keeps
 * its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS).
 * @param out   Receives the compact form when the result is ROMANIA_COD_NUMERIC_PERSONAL_OK, and
 *              the empty string
 *              otherwise; NULL is rejected as ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS.
 * @return The same result as romania_cod_numeric_personal_validate().
 */
romania_cod_numeric_personal_result romania_cod_numeric_personal_parse(const char *value, romania_cod_numeric_personal_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ROMANIA_COD_NUMERIC_PERSONAL_OK). It never contains any part
 * of the input.
 *
 * @param result A romania_cod_numeric_personal_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *romania_cod_numeric_personal_describe(romania_cod_numeric_personal_result result);

#ifdef __cplusplus
}
#endif

#endif /* ROMANIA_COD_NUMERIC_PERSONAL_H */
