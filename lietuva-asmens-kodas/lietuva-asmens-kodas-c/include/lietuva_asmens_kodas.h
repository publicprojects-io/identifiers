/**
 * @file lietuva_asmens_kodas.h
 * @brief Validate the Personal Code of Lithuania (Asmens kodas (AK)).
 *
 * Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in
 * the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth;
 * NNN is a serial number; and C is a Modulus-11 check digit.
 *
 * Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the
 * 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass
 * Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - LIETUVA_ASMENS_KODAS_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - LIETUVA_ASMENS_KODAS_LENGTH: too few or too many characters once separators are removed.
 * - LIETUVA_ASMENS_KODAS_STRUCTURE: a rule of the scheme is broken, such as an unassigned prefix, a
 *   reserved block, a region code that does not exist, or a serial that is never issued.
 * - LIETUVA_ASMENS_KODAS_DATE: the embedded date of birth is not a real calendar date.
 * - LIETUVA_ASMENS_KODAS_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate lietuva-asmens-kodas: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef LIETUVA_ASMENS_KODAS_H
#define LIETUVA_ASMENS_KODAS_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: LIETUVA_ASMENS_KODAS_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with lietuva_asmens_kodas_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum lietuva_asmens_kodas_result {
    /** Every rule passes: the value is well formed. */
    LIETUVA_ASMENS_KODAS_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    LIETUVA_ASMENS_KODAS_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    LIETUVA_ASMENS_KODAS_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    LIETUVA_ASMENS_KODAS_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    LIETUVA_ASMENS_KODAS_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    LIETUVA_ASMENS_KODAS_STRUCTURE = 5,
} lietuva_asmens_kodas_result;

/**
 * The size of lietuva_asmens_kodas_value::compact: longer than the compact form of any valid value.
 */
#define LIETUVA_ASMENS_KODAS_VALUE_CAPACITY 64

/**
 * A Personal Code (Lithuania) that has passed lietuva_asmens_kodas_validate(), held in its compact
 * form. Make one with lietuva_asmens_kodas_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct lietuva_asmens_kodas_value {
    /** The compact form, NUL-terminated. */
    char compact[LIETUVA_ASMENS_KODAS_VALUE_CAPACITY];
} lietuva_asmens_kodas_value;

/**
 * Validates a Personal Code (Lithuania). The value is first reduced to its compact form (see
 * lietuva_asmens_kodas_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              LIETUVA_ASMENS_KODAS_CHARACTERS.
 * @return LIETUVA_ASMENS_KODAS_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
lietuva_asmens_kodas_result lietuva_asmens_kodas_validate(const char *value);

/**
 * True when lietuva_asmens_kodas_validate() returns LIETUVA_ASMENS_KODAS_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool lietuva_asmens_kodas_is_valid(const char *value);

/**
 * As lietuva_asmens_kodas_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as LIETUVA_ASMENS_KODAS_CHARACTERS.
 * @param length The number of bytes.
 */
lietuva_asmens_kodas_result lietuva_asmens_kodas_validate_n(const char *value, size_t length);

/**
 * True when lietuva_asmens_kodas_validate_n() returns LIETUVA_ASMENS_KODAS_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool lietuva_asmens_kodas_is_valid_n(const char *value, size_t length);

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
size_t lietuva_asmens_kodas_compact(const char *value, char *out, size_t out_size);

/**
 * As lietuva_asmens_kodas_compact(), for a string given by its bytes and length rather than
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
size_t lietuva_asmens_kodas_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as lietuva_asmens_kodas_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as LIETUVA_ASMENS_KODAS_CHARACTERS).
 * @param out   Receives the compact form when the result is LIETUVA_ASMENS_KODAS_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as LIETUVA_ASMENS_KODAS_CHARACTERS.
 * @return The same result as lietuva_asmens_kodas_validate().
 */
lietuva_asmens_kodas_result lietuva_asmens_kodas_parse(const char *value, lietuva_asmens_kodas_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for LIETUVA_ASMENS_KODAS_OK). It never contains any part of the
 * input.
 *
 * @param result A lietuva_asmens_kodas_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *lietuva_asmens_kodas_describe(lietuva_asmens_kodas_result result);

#ifdef __cplusplus
}
#endif

#endif /* LIETUVA_ASMENS_KODAS_H */
