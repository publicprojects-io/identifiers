/**
 * @file australia_individual_healthcare_identifier.h
 * @brief Validate the Individual Healthcare Identifier (IHI) of Australia (Individual Healthcare
 *     Identifier (IHI)).
 *
 * Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving
 * healthcare in Australia, used to link records in My Health Record and other national digital
 * health services.
 *
 * Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH: too few or too many characters once
 *   separators are removed.
 * - AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE: a rule of the scheme is broken, such as
 *   an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
 *   never issued.
 * - AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM: the check digit or check letter does not
 *   match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate australia-individual-healthcare-identifier: same
 * rules, same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_H
#define AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with australia_individual_healthcare_identifier_describe();
 * the description never contains any part of the input, so it is safe to log.
 */
typedef enum australia_individual_healthcare_identifier_result {
    /** Every rule passes: the value is well formed. */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). For this identifier: a rule of the scheme is broken, such as an
     * unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
     * never issued.
     */
    AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE = 5,
} australia_individual_healthcare_identifier_result;

/**
 * The size of australia_individual_healthcare_identifier_value::compact: longer than the compact
 * form of any valid value.
 */
#define AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_VALUE_CAPACITY 64

/**
 * A Individual Healthcare Identifier (IHI) (Australia) that has passed
 * australia_individual_healthcare_identifier_validate(), held in its compact form. Make one with
 * australia_individual_healthcare_identifier_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct australia_individual_healthcare_identifier_value {
    /** The compact form, NUL-terminated. */
    char compact[AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_VALUE_CAPACITY];
} australia_individual_healthcare_identifier_value;

/**
 * Validates a Individual Healthcare Identifier (IHI) (Australia). The value is first reduced to its
 * compact form (see australia_individual_healthcare_identifier_compact()); the rules then run in
 * order and the first one broken is returned. A passing value is well formed; it is not proof that
 * the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS.
 * @return AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK when every rule passes, otherwise the kind
 *     of the first rule broken.
 */
australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_validate(const char *value);

/**
 * True when australia_individual_healthcare_identifier_validate() returns
 * AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool australia_individual_healthcare_identifier_is_valid(const char *value);

/**
 * As australia_individual_healthcare_identifier_validate(), for a string given by its bytes and
 * length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS.
 * @param length The number of bytes.
 */
australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_validate_n(const char *value, size_t length);

/**
 * True when australia_individual_healthcare_identifier_validate_n() returns
 * AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool australia_individual_healthcare_identifier_is_valid_n(const char *value, size_t length);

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
size_t australia_individual_healthcare_identifier_compact(const char *value, char *out, size_t out_size);

/**
 * As australia_individual_healthcare_identifier_compact(), for a string given by its bytes and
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
size_t australia_individual_healthcare_identifier_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as australia_individual_healthcare_identifier_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK, and the empty string
 * otherwise; NULL is rejected as AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS.
 * @return The same result as australia_individual_healthcare_identifier_validate().
 */
australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_parse(const char *value, australia_individual_healthcare_identifier_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK). It never
 * contains any part of the input.
 *
 * @param result A australia_individual_healthcare_identifier_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *australia_individual_healthcare_identifier_describe(australia_individual_healthcare_identifier_result result);

#ifdef __cplusplus
}
#endif

#endif /* AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_H */
