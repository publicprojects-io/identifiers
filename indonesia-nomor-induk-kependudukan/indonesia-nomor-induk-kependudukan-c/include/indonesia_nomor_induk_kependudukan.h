/**
 * @file indonesia_nomor_induk_kependudukan.h
 * @brief Validate the Population Identification Number (NIK) of Indonesia (Nomor Induk Kependudukan
 *     (NIK)).
 *
 * Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a
 * woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH: too few or too many characters once separators are
 *   removed.
 * - INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE: the embedded date of birth is not a real calendar
 *   date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate indonesia-nomor-induk-kependudukan: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_H
#define INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with indonesia_nomor_induk_kependudukan_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum indonesia_nomor_induk_kependudukan_result {
    /** Every rule passes: the value is well formed. */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE = 5,
} indonesia_nomor_induk_kependudukan_result;

/**
 * The size of indonesia_nomor_induk_kependudukan_value::compact: longer than the compact form of
 * any valid value.
 */
#define INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_VALUE_CAPACITY 64

/**
 * A Population Identification Number (NIK) (Indonesia) that has passed
 * indonesia_nomor_induk_kependudukan_validate(), held in its compact form. Make one with
 * indonesia_nomor_induk_kependudukan_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct indonesia_nomor_induk_kependudukan_value {
    /** The compact form, NUL-terminated. */
    char compact[INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_VALUE_CAPACITY];
} indonesia_nomor_induk_kependudukan_value;

/**
 * Validates a Population Identification Number (NIK) (Indonesia). The value is first reduced to its
 * compact form (see indonesia_nomor_induk_kependudukan_compact()); the rules then run in order and
 * the first one broken is returned. A passing value is well formed; it is not proof that the
 * identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS.
 * @return INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate(const char *value);

/**
 * True when indonesia_nomor_induk_kependudukan_validate() returns
 * INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool indonesia_nomor_induk_kependudukan_is_valid(const char *value);

/**
 * As indonesia_nomor_induk_kependudukan_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS.
 * @param length The number of bytes.
 */
indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate_n(const char *value, size_t length);

/**
 * True when indonesia_nomor_induk_kependudukan_validate_n() returns
 * INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool indonesia_nomor_induk_kependudukan_is_valid_n(const char *value, size_t length);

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
size_t indonesia_nomor_induk_kependudukan_compact(const char *value, char *out, size_t out_size);

/**
 * As indonesia_nomor_induk_kependudukan_compact(), for a string given by its bytes and length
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
size_t indonesia_nomor_induk_kependudukan_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as indonesia_nomor_induk_kependudukan_validate() does and, when it is valid,
 * keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS).
 * @param out   Receives the compact form when the result is INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK,
 *              and the empty string
 *              otherwise; NULL is rejected as INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS.
 * @return The same result as indonesia_nomor_induk_kependudukan_validate().
 */
indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_parse(const char *value, indonesia_nomor_induk_kependudukan_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK). It never contains any
 * part of the input.
 *
 * @param result A indonesia_nomor_induk_kependudukan_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *indonesia_nomor_induk_kependudukan_describe(indonesia_nomor_induk_kependudukan_result result);

#ifdef __cplusplus
}
#endif

#endif /* INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_H */
