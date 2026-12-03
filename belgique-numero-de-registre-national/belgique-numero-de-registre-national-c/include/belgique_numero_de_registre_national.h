/**
 * @file belgique_numero_de_registre_national.h
 * @brief Validate the National Register Number (NRN) of Belgium (Numéro de Registre National /
 *     Rijksregisternummer (NRN)).
 *
 * Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
 * ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
 *
 * Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
 * equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
 * 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for
 * an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
 * issued.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH: too few or too many characters once separators are
 *   removed.
 * - BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE: the embedded date of birth is not a real calendar
 *   date.
 * - BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM: the check digit or check letter does not match
 *   the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate belgique-numero-de-registre-national: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_H
#define BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with belgique_numero_de_registre_national_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum belgique_numero_de_registre_national_result {
    /** Every rule passes: the value is well formed. */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE = 5,
} belgique_numero_de_registre_national_result;

/**
 * The size of belgique_numero_de_registre_national_value::compact: longer than the compact form of
 * any valid value.
 */
#define BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_VALUE_CAPACITY 64

/**
 * A National Register Number (NRN) (Belgium) that has passed
 * belgique_numero_de_registre_national_validate(), held in its compact form. Make one with
 * belgique_numero_de_registre_national_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct belgique_numero_de_registre_national_value {
    /** The compact form, NUL-terminated. */
    char compact[BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_VALUE_CAPACITY];
} belgique_numero_de_registre_national_value;

/**
 * Validates a National Register Number (NRN) (Belgium). The value is first reduced to its compact
 * form (see belgique_numero_de_registre_national_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS.
 * @return BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate(const char *value);

/**
 * True when belgique_numero_de_registre_national_validate() returns
 * BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool belgique_numero_de_registre_national_is_valid(const char *value);

/**
 * As belgique_numero_de_registre_national_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS.
 * @param length The number of bytes.
 */
belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate_n(const char *value, size_t length);

/**
 * True when belgique_numero_de_registre_national_validate_n() returns
 * BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool belgique_numero_de_registre_national_is_valid_n(const char *value, size_t length);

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
size_t belgique_numero_de_registre_national_compact(const char *value, char *out, size_t out_size);

/**
 * As belgique_numero_de_registre_national_compact(), for a string given by its bytes and length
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
size_t belgique_numero_de_registre_national_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as belgique_numero_de_registre_national_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK, and the empty string
 *              otherwise; NULL is rejected as BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS.
 * @return The same result as belgique_numero_de_registre_national_validate().
 */
belgique_numero_de_registre_national_result belgique_numero_de_registre_national_parse(const char *value, belgique_numero_de_registre_national_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK). It never contains
 * any part of the input.
 *
 * @param result A belgique_numero_de_registre_national_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *belgique_numero_de_registre_national_describe(belgique_numero_de_registre_national_result result);

#ifdef __cplusplus
}
#endif

#endif /* BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_H */
