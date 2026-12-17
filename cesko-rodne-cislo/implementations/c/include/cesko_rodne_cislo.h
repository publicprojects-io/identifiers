/**
 * @file cesko_rodne_cislo.h
 * @brief Validate the Birth Number / National Identification Number of Czech Republic (Rodné číslo
 *     (RČ)).
 *
 * Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of
 * birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial
 * numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for
 * people born before 1 January 1954). A ten-digit number must be divisible by 11.
 *
 * YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
 * divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
 * The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - CESKO_RODNE_CISLO_CHARACTERS: a character outside the identifier's alphabet, such as a letter
 *   where only digits belong, a lower-case letter, or a symbol.
 * - CESKO_RODNE_CISLO_LENGTH: too few or too many characters once separators are removed.
 * - CESKO_RODNE_CISLO_STRUCTURE: a rule of the scheme is broken, such as an unassigned prefix, a
 *   reserved block, a region code that does not exist, or a serial that is never issued.
 * - CESKO_RODNE_CISLO_DATE: the embedded date of birth is not a real calendar date.
 * - CESKO_RODNE_CISLO_CHECKSUM: the check digit or check letter does not match the rest of the
 *   number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate cesko-rodne-cislo: same rules, same error kinds,
 * same worked examples. The contract is in spec/index.md.
 */
#ifndef CESKO_RODNE_CISLO_H
#define CESKO_RODNE_CISLO_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: CESKO_RODNE_CISLO_OK, or why the identifier failed (which rule it
 * broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with cesko_rodne_cislo_describe(); the description never
 * contains any part of the input, so it is safe to log.
 */
typedef enum cesko_rodne_cislo_result {
    /** Every rule passes: the value is well formed. */
    CESKO_RODNE_CISLO_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    CESKO_RODNE_CISLO_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    CESKO_RODNE_CISLO_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    CESKO_RODNE_CISLO_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    CESKO_RODNE_CISLO_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    CESKO_RODNE_CISLO_STRUCTURE = 5,
} cesko_rodne_cislo_result;

/**
 * The size of cesko_rodne_cislo_value::compact: longer than the compact form of any valid value.
 */
#define CESKO_RODNE_CISLO_VALUE_CAPACITY 64

/**
 * A Birth Number / National Identification Number (Czech Republic) that has passed
 * cesko_rodne_cislo_validate(), held in its compact form. Make one with cesko_rodne_cislo_parse();
 * two spellings of one identifier give equal compact strings (compare them with strcmp).
 */
typedef struct cesko_rodne_cislo_value {
    /** The compact form, NUL-terminated. */
    char compact[CESKO_RODNE_CISLO_VALUE_CAPACITY];
} cesko_rodne_cislo_value;

/**
 * Validates a Birth Number / National Identification Number (Czech Republic). The value is first
 * reduced to its compact form (see cesko_rodne_cislo_compact()); the rules then run in order and
 * the first one broken is returned. A passing value is well formed; it is not proof that the
 * identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              CESKO_RODNE_CISLO_CHARACTERS.
 * @return CESKO_RODNE_CISLO_OK when every rule passes, otherwise the kind of the first rule broken.
 */
cesko_rodne_cislo_result cesko_rodne_cislo_validate(const char *value);

/**
 * True when cesko_rodne_cislo_validate() returns CESKO_RODNE_CISLO_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool cesko_rodne_cislo_is_valid(const char *value);

/**
 * As cesko_rodne_cislo_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as CESKO_RODNE_CISLO_CHARACTERS.
 * @param length The number of bytes.
 */
cesko_rodne_cislo_result cesko_rodne_cislo_validate_n(const char *value, size_t length);

/**
 * True when cesko_rodne_cislo_validate_n() returns CESKO_RODNE_CISLO_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool cesko_rodne_cislo_is_valid_n(const char *value, size_t length);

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
size_t cesko_rodne_cislo_compact(const char *value, char *out, size_t out_size);

/**
 * As cesko_rodne_cislo_compact(), for a string given by its bytes and length rather than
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
size_t cesko_rodne_cislo_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as cesko_rodne_cislo_validate() does and, when it is valid, keeps its compact
 * form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as CESKO_RODNE_CISLO_CHARACTERS).
 * @param out   Receives the compact form when the result is CESKO_RODNE_CISLO_OK, and the empty
 *              string
 *              otherwise; NULL is rejected as CESKO_RODNE_CISLO_CHARACTERS.
 * @return The same result as cesko_rodne_cislo_validate().
 */
cesko_rodne_cislo_result cesko_rodne_cislo_parse(const char *value, cesko_rodne_cislo_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for CESKO_RODNE_CISLO_OK). It never contains any part of the
 * input.
 *
 * @param result A cesko_rodne_cislo_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *cesko_rodne_cislo_describe(cesko_rodne_cislo_result result);

#ifdef __cplusplus
}
#endif

#endif /* CESKO_RODNE_CISLO_H */
