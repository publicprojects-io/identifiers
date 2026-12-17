/**
 * @file taiwan_guomin_shenfenzheng_tongyi_bianhao.h
 * @brief Validate the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng
 *     Tǒngyī Biānhào)).
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH: too few or too many characters once
 *   separators are removed.
 * - TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE: a rule of the scheme is broken, such as an
 *   unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM: the check digit or check letter does not
 *   match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate taiwan-guomin-shenfenzheng-tongyi-bianhao: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_H
#define TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with taiwan_guomin_shenfenzheng_tongyi_bianhao_describe();
 * the description never contains any part of the input, so it is safe to log.
 */
typedef enum taiwan_guomin_shenfenzheng_tongyi_bianhao_result {
    /** Every rule passes: the value is well formed. */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE = 5,
} taiwan_guomin_shenfenzheng_tongyi_bianhao_result;

/**
 * The size of taiwan_guomin_shenfenzheng_tongyi_bianhao_value::compact: longer than the compact
 * form of any valid value.
 */
#define TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_VALUE_CAPACITY 64

/**
 * A National Identification Card Number (Taiwan) that has passed
 * taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(), held in its compact form. Make one with
 * taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct taiwan_guomin_shenfenzheng_tongyi_bianhao_value {
    /** The compact form, NUL-terminated. */
    char compact[TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_VALUE_CAPACITY];
} taiwan_guomin_shenfenzheng_tongyi_bianhao_value;

/**
 * Validates a National Identification Card Number (Taiwan). The value is first reduced to its
 * compact form (see taiwan_guomin_shenfenzheng_tongyi_bianhao_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS.
 * @return TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK when every rule passes, otherwise the kind
 *     of the first rule broken.
 */
taiwan_guomin_shenfenzheng_tongyi_bianhao_result taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(const char *value);

/**
 * True when taiwan_guomin_shenfenzheng_tongyi_bianhao_validate() returns
 * TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(const char *value);

/**
 * As taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS.
 * @param length The number of bytes.
 */
taiwan_guomin_shenfenzheng_tongyi_bianhao_result taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n(const char *value, size_t length);

/**
 * True when taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n() returns
 * TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid_n(const char *value, size_t length);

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
size_t taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(const char *value, char *out, size_t out_size);

/**
 * As taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(), for a string given by its bytes and
 * length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t taiwan_guomin_shenfenzheng_tongyi_bianhao_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as taiwan_guomin_shenfenzheng_tongyi_bianhao_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK, and the empty string
 *              otherwise; NULL is rejected as TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS.
 * @return The same result as taiwan_guomin_shenfenzheng_tongyi_bianhao_validate().
 */
taiwan_guomin_shenfenzheng_tongyi_bianhao_result taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(const char *value, taiwan_guomin_shenfenzheng_tongyi_bianhao_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK). It never
 * contains any part of the input.
 *
 * @param result A taiwan_guomin_shenfenzheng_tongyi_bianhao_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(taiwan_guomin_shenfenzheng_tongyi_bianhao_result result);

#ifdef __cplusplus
}
#endif

#endif /* TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_H */
