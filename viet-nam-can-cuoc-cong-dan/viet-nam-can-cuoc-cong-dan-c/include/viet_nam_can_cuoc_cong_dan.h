/**
 * @file viet_nam_can_cuoc_cong_dan.h
 * @brief Validate the Citizen Identification Number (CCCD) of Viet Nam (Số căn cước công dân
 *     (CCCD)).
 *
 * Twelve digits: a three-digit code for the province or country of registration, one digit for
 * gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the
 * 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits.
 * There is no published check digit.
 *
 * Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two
 * digits of the year of birth, and six random digits. No check digit is published.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS: a character outside the identifier's alphabet, such as a
 *   letter where only digits belong, a lower-case letter, or a symbol.
 * - VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate viet-nam-can-cuoc-cong-dan: same rules, same error
 * kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef VIET_NAM_CAN_CUOC_CONG_DAN_H
#define VIET_NAM_CAN_CUOC_CONG_DAN_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: VIET_NAM_CAN_CUOC_CONG_DAN_OK, or why the identifier failed (which rule
 * it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with viet_nam_can_cuoc_cong_dan_describe(); the description
 * never contains any part of the input, so it is safe to log.
 */
typedef enum viet_nam_can_cuoc_cong_dan_result {
    /** Every rule passes: the value is well formed. */
    VIET_NAM_CAN_CUOC_CONG_DAN_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    VIET_NAM_CAN_CUOC_CONG_DAN_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    VIET_NAM_CAN_CUOC_CONG_DAN_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    VIET_NAM_CAN_CUOC_CONG_DAN_STRUCTURE = 5,
} viet_nam_can_cuoc_cong_dan_result;

/**
 * The size of viet_nam_can_cuoc_cong_dan_value::compact: longer than the compact form of any valid
 * value.
 */
#define VIET_NAM_CAN_CUOC_CONG_DAN_VALUE_CAPACITY 64

/**
 * A Citizen Identification Number (CCCD) (Viet Nam) that has passed
 * viet_nam_can_cuoc_cong_dan_validate(), held in its compact form. Make one with
 * viet_nam_can_cuoc_cong_dan_parse(); two spellings of one identifier give equal compact strings
 * (compare them with strcmp).
 */
typedef struct viet_nam_can_cuoc_cong_dan_value {
    /** The compact form, NUL-terminated. */
    char compact[VIET_NAM_CAN_CUOC_CONG_DAN_VALUE_CAPACITY];
} viet_nam_can_cuoc_cong_dan_value;

/**
 * Validates a Citizen Identification Number (CCCD) (Viet Nam). The value is first reduced to its
 * compact form (see viet_nam_can_cuoc_cong_dan_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS.
 * @return VIET_NAM_CAN_CUOC_CONG_DAN_OK when every rule passes, otherwise the kind of the first
 *     rule broken.
 */
viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_validate(const char *value);

/**
 * True when viet_nam_can_cuoc_cong_dan_validate() returns VIET_NAM_CAN_CUOC_CONG_DAN_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool viet_nam_can_cuoc_cong_dan_is_valid(const char *value);

/**
 * As viet_nam_can_cuoc_cong_dan_validate(), for a string given by its bytes and length rather than
 * NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS.
 * @param length The number of bytes.
 */
viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_validate_n(const char *value, size_t length);

/**
 * True when viet_nam_can_cuoc_cong_dan_validate_n() returns VIET_NAM_CAN_CUOC_CONG_DAN_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool viet_nam_can_cuoc_cong_dan_is_valid_n(const char *value, size_t length);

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
size_t viet_nam_can_cuoc_cong_dan_compact(const char *value, char *out, size_t out_size);

/**
 * As viet_nam_can_cuoc_cong_dan_compact(), for a string given by its bytes and length rather than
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
size_t viet_nam_can_cuoc_cong_dan_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as viet_nam_can_cuoc_cong_dan_validate() does and, when it is valid, keeps
 * its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS).
 * @param out   Receives the compact form when the result is VIET_NAM_CAN_CUOC_CONG_DAN_OK, and the
 *              empty string
 *              otherwise; NULL is rejected as VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS.
 * @return The same result as viet_nam_can_cuoc_cong_dan_validate().
 */
viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_parse(const char *value, viet_nam_can_cuoc_cong_dan_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for VIET_NAM_CAN_CUOC_CONG_DAN_OK). It never contains any part of
 * the input.
 *
 * @param result A viet_nam_can_cuoc_cong_dan_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *viet_nam_can_cuoc_cong_dan_describe(viet_nam_can_cuoc_cong_dan_result result);

#ifdef __cplusplus
}
#endif

#endif /* VIET_NAM_CAN_CUOC_CONG_DAN_H */
