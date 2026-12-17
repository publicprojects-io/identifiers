/**
 * @file italia_codice_fiscale.h
 * @brief Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
 *
 * Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
 * letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
 * for women), place of birth (4-character Belfiore code), and a final check letter. Example:
 * RSSMRA62B25E205I.
 *
 * Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - ITALIA_CODICE_FISCALE_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - ITALIA_CODICE_FISCALE_LENGTH: too few or too many characters once separators are removed.
 * - ITALIA_CODICE_FISCALE_STRUCTURE: a rule of the scheme is broken, such as an unassigned prefix,
 *   a reserved block, a region code that does not exist, or a serial that is never issued.
 * - ITALIA_CODICE_FISCALE_DATE: the embedded date of birth is not a real calendar date.
 * - ITALIA_CODICE_FISCALE_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate italia-codice-fiscale: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef ITALIA_CODICE_FISCALE_H
#define ITALIA_CODICE_FISCALE_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: ITALIA_CODICE_FISCALE_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with italia_codice_fiscale_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum italia_codice_fiscale_result {
    /** Every rule passes: the value is well formed. */
    ITALIA_CODICE_FISCALE_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    ITALIA_CODICE_FISCALE_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    ITALIA_CODICE_FISCALE_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    ITALIA_CODICE_FISCALE_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    ITALIA_CODICE_FISCALE_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    ITALIA_CODICE_FISCALE_STRUCTURE = 5,
} italia_codice_fiscale_result;

/**
 * The size of italia_codice_fiscale_value::compact: longer than the compact form of any valid
 * value.
 */
#define ITALIA_CODICE_FISCALE_VALUE_CAPACITY 64

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed italia_codice_fiscale_validate(), held in its
 * compact form. Make one with italia_codice_fiscale_parse(); two spellings of one identifier give
 * equal compact strings (compare them with strcmp).
 */
typedef struct italia_codice_fiscale_value {
    /** The compact form, NUL-terminated. */
    char compact[ITALIA_CODICE_FISCALE_VALUE_CAPACITY];
} italia_codice_fiscale_value;

/**
 * Validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to its compact form (see
 * italia_codice_fiscale_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              ITALIA_CODICE_FISCALE_CHARACTERS.
 * @return ITALIA_CODICE_FISCALE_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
italia_codice_fiscale_result italia_codice_fiscale_validate(const char *value);

/**
 * True when italia_codice_fiscale_validate() returns ITALIA_CODICE_FISCALE_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool italia_codice_fiscale_is_valid(const char *value);

/**
 * As italia_codice_fiscale_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as ITALIA_CODICE_FISCALE_CHARACTERS.
 * @param length The number of bytes.
 */
italia_codice_fiscale_result italia_codice_fiscale_validate_n(const char *value, size_t length);

/**
 * True when italia_codice_fiscale_validate_n() returns ITALIA_CODICE_FISCALE_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool italia_codice_fiscale_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier as the validator reads it:
 * separators removed (removes spaces only); nothing else is touched. It never fails: validation,
 * not normalization, decides whether a value is acceptable. Applying it twice gives the same result
 * as applying it once.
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
size_t italia_codice_fiscale_compact(const char *value, char *out, size_t out_size);

/**
 * As italia_codice_fiscale_compact(), for a string given by its bytes and length rather than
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
size_t italia_codice_fiscale_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as italia_codice_fiscale_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as ITALIA_CODICE_FISCALE_CHARACTERS).
 * @param out   Receives the compact form when the result is ITALIA_CODICE_FISCALE_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as ITALIA_CODICE_FISCALE_CHARACTERS.
 * @return The same result as italia_codice_fiscale_validate().
 */
italia_codice_fiscale_result italia_codice_fiscale_parse(const char *value, italia_codice_fiscale_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for ITALIA_CODICE_FISCALE_OK). It never contains any part of the
 * input.
 *
 * @param result A italia_codice_fiscale_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *italia_codice_fiscale_describe(italia_codice_fiscale_result result);

#ifdef __cplusplus
}
#endif

#endif /* ITALIA_CODICE_FISCALE_H */
