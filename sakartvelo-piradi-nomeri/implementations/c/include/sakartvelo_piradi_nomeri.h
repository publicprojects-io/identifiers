/**
 * @file sakartvelo_piradi_nomeri.h
 * @brief Validate the Personal Number of Georgia (პირადი ნომერი (Piradi nomeri)).
 *
 * Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a
 * check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or
 * sex, and the check-digit formula is not published, so only the length and digits can be checked.
 * The same number is a citizen's tax identification number.
 *
 * Eleven digits, the personal number: an administrative-unit code, a check digit, a
 * territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
 * check-digit formula is not published, so only the length and the digits are checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - SAKARTVELO_PIRADI_NOMERI_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - SAKARTVELO_PIRADI_NOMERI_LENGTH: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate sakartvelo-piradi-nomeri: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef SAKARTVELO_PIRADI_NOMERI_H
#define SAKARTVELO_PIRADI_NOMERI_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: SAKARTVELO_PIRADI_NOMERI_OK, or why the identifier failed (which rule
 * it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with sakartvelo_piradi_nomeri_describe(); the description
 * never contains any part of the input, so it is safe to log.
 */
typedef enum sakartvelo_piradi_nomeri_result {
    /** Every rule passes: the value is well formed. */
    SAKARTVELO_PIRADI_NOMERI_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    SAKARTVELO_PIRADI_NOMERI_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    SAKARTVELO_PIRADI_NOMERI_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    SAKARTVELO_PIRADI_NOMERI_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    SAKARTVELO_PIRADI_NOMERI_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    SAKARTVELO_PIRADI_NOMERI_STRUCTURE = 5,
} sakartvelo_piradi_nomeri_result;

/**
 * The size of sakartvelo_piradi_nomeri_value::compact: longer than the compact form of any valid
 * value.
 */
#define SAKARTVELO_PIRADI_NOMERI_VALUE_CAPACITY 64

/**
 * A Personal Number (Georgia) that has passed sakartvelo_piradi_nomeri_validate(), held in its
 * compact form. Make one with sakartvelo_piradi_nomeri_parse(); two spellings of one identifier
 * give equal compact strings (compare them with strcmp).
 */
typedef struct sakartvelo_piradi_nomeri_value {
    /** The compact form, NUL-terminated. */
    char compact[SAKARTVELO_PIRADI_NOMERI_VALUE_CAPACITY];
} sakartvelo_piradi_nomeri_value;

/**
 * Validates a Personal Number (Georgia). The value is first reduced to its compact form (see
 * sakartvelo_piradi_nomeri_compact()); the rules then run in order and the first one broken is
 * returned. A passing value is well formed; it is not proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              SAKARTVELO_PIRADI_NOMERI_CHARACTERS.
 * @return SAKARTVELO_PIRADI_NOMERI_OK when every rule passes, otherwise the kind of the first rule
 *     broken.
 */
sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_validate(const char *value);

/**
 * True when sakartvelo_piradi_nomeri_validate() returns SAKARTVELO_PIRADI_NOMERI_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool sakartvelo_piradi_nomeri_is_valid(const char *value);

/**
 * As sakartvelo_piradi_nomeri_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as SAKARTVELO_PIRADI_NOMERI_CHARACTERS.
 * @param length The number of bytes.
 */
sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_validate_n(const char *value, size_t length);

/**
 * True when sakartvelo_piradi_nomeri_validate_n() returns SAKARTVELO_PIRADI_NOMERI_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool sakartvelo_piradi_nomeri_is_valid_n(const char *value, size_t length);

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
size_t sakartvelo_piradi_nomeri_compact(const char *value, char *out, size_t out_size);

/**
 * As sakartvelo_piradi_nomeri_compact(), for a string given by its bytes and length rather than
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
size_t sakartvelo_piradi_nomeri_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as sakartvelo_piradi_nomeri_validate() does and, when it is valid, keeps its
 * compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as SAKARTVELO_PIRADI_NOMERI_CHARACTERS).
 * @param out   Receives the compact form when the result is SAKARTVELO_PIRADI_NOMERI_OK, and the
 *              empty string
 *              otherwise; NULL is rejected as SAKARTVELO_PIRADI_NOMERI_CHARACTERS.
 * @return The same result as sakartvelo_piradi_nomeri_validate().
 */
sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_parse(const char *value, sakartvelo_piradi_nomeri_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for SAKARTVELO_PIRADI_NOMERI_OK). It never contains any part of
 * the input.
 *
 * @param result A sakartvelo_piradi_nomeri_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *sakartvelo_piradi_nomeri_describe(sakartvelo_piradi_nomeri_result result);

#ifdef __cplusplus
}
#endif

#endif /* SAKARTVELO_PIRADI_NOMERI_H */
