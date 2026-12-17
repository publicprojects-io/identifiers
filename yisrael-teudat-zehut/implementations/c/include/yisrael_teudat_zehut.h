/**
 * @file yisrael_teudat_zehut.h
 * @brief Validate the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10. Every resident registers with
 * a Kupat Cholim (statutory health fund) against this number.
 *
 * Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - YISRAEL_TEUDAT_ZEHUT_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - YISRAEL_TEUDAT_ZEHUT_LENGTH: too few or too many characters once separators are removed.
 * - YISRAEL_TEUDAT_ZEHUT_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate yisrael-teudat-zehut: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef YISRAEL_TEUDAT_ZEHUT_H
#define YISRAEL_TEUDAT_ZEHUT_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: YISRAEL_TEUDAT_ZEHUT_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with yisrael_teudat_zehut_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum yisrael_teudat_zehut_result {
    /** Every rule passes: the value is well formed. */
    YISRAEL_TEUDAT_ZEHUT_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    YISRAEL_TEUDAT_ZEHUT_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    YISRAEL_TEUDAT_ZEHUT_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    YISRAEL_TEUDAT_ZEHUT_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    YISRAEL_TEUDAT_ZEHUT_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    YISRAEL_TEUDAT_ZEHUT_STRUCTURE = 5,
} yisrael_teudat_zehut_result;

/**
 * The size of yisrael_teudat_zehut_value::compact: longer than the compact form of any valid value.
 */
#define YISRAEL_TEUDAT_ZEHUT_VALUE_CAPACITY 64

/**
 * A Israeli Identity Number (Israel) that has passed yisrael_teudat_zehut_validate(), held in its
 * compact form. Make one with yisrael_teudat_zehut_parse(); two spellings of one identifier give
 * equal compact strings (compare them with strcmp).
 */
typedef struct yisrael_teudat_zehut_value {
    /** The compact form, NUL-terminated. */
    char compact[YISRAEL_TEUDAT_ZEHUT_VALUE_CAPACITY];
} yisrael_teudat_zehut_value;

/**
 * Validates a Israeli Identity Number (Israel). The value is first reduced to its compact form (see
 * yisrael_teudat_zehut_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              YISRAEL_TEUDAT_ZEHUT_CHARACTERS.
 * @return YISRAEL_TEUDAT_ZEHUT_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
yisrael_teudat_zehut_result yisrael_teudat_zehut_validate(const char *value);

/**
 * True when yisrael_teudat_zehut_validate() returns YISRAEL_TEUDAT_ZEHUT_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool yisrael_teudat_zehut_is_valid(const char *value);

/**
 * As yisrael_teudat_zehut_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as YISRAEL_TEUDAT_ZEHUT_CHARACTERS.
 * @param length The number of bytes.
 */
yisrael_teudat_zehut_result yisrael_teudat_zehut_validate_n(const char *value, size_t length);

/**
 * True when yisrael_teudat_zehut_validate_n() returns YISRAEL_TEUDAT_ZEHUT_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool yisrael_teudat_zehut_is_valid_n(const char *value, size_t length);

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
size_t yisrael_teudat_zehut_compact(const char *value, char *out, size_t out_size);

/**
 * As yisrael_teudat_zehut_compact(), for a string given by its bytes and length rather than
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
size_t yisrael_teudat_zehut_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as yisrael_teudat_zehut_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as YISRAEL_TEUDAT_ZEHUT_CHARACTERS).
 * @param out   Receives the compact form when the result is YISRAEL_TEUDAT_ZEHUT_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as YISRAEL_TEUDAT_ZEHUT_CHARACTERS.
 * @return The same result as yisrael_teudat_zehut_validate().
 */
yisrael_teudat_zehut_result yisrael_teudat_zehut_parse(const char *value, yisrael_teudat_zehut_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for YISRAEL_TEUDAT_ZEHUT_OK). It never contains any part of the
 * input.
 *
 * @param result A yisrael_teudat_zehut_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *yisrael_teudat_zehut_describe(yisrael_teudat_zehut_result result);

#ifdef __cplusplus
}
#endif

#endif /* YISRAEL_TEUDAT_ZEHUT_H */
