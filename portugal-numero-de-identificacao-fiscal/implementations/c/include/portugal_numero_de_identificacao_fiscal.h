/**
 * @file portugal_numero_de_identificacao_fiscal.h
 * @brief Validate the Tax Identification Number (NIF) of Portugal (Número de Identificação Fiscal
 *     (NIF)).
 *
 * Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes
 * the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to
 * withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71
 * non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated
 * by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders
 * (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents
 * without permanent establishment; 99 civil societies without legal personality.
 *
 * Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10
 * or 11.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS: a character outside the identifier's
 *   alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH: too few or too many characters once separators
 *   are removed.
 * - PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM: the check digit or check letter does not
 *   match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate portugal-numero-de-identificacao-fiscal: same rules,
 * same error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_H
#define PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK, or why the identifier
 * failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with portugal_numero_de_identificacao_fiscal_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum portugal_numero_de_identificacao_fiscal_result {
    /** Every rule passes: the value is well formed. */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_STRUCTURE = 5,
} portugal_numero_de_identificacao_fiscal_result;

/**
 * The size of portugal_numero_de_identificacao_fiscal_value::compact: longer than the compact form
 * of any valid value.
 */
#define PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_VALUE_CAPACITY 64

/**
 * A Tax Identification Number (NIF) (Portugal) that has passed
 * portugal_numero_de_identificacao_fiscal_validate(), held in its compact form. Make one with
 * portugal_numero_de_identificacao_fiscal_parse(); two spellings of one identifier give equal
 * compact strings (compare them with strcmp).
 */
typedef struct portugal_numero_de_identificacao_fiscal_value {
    /** The compact form, NUL-terminated. */
    char compact[PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_VALUE_CAPACITY];
} portugal_numero_de_identificacao_fiscal_value;

/**
 * Validates a Tax Identification Number (NIF) (Portugal). The value is first reduced to its compact
 * form (see portugal_numero_de_identificacao_fiscal_compact()); the rules then run in order and the
 * first one broken is returned. A passing value is well formed; it is not proof that the identifier
 * was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS.
 * @return PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK when every rule passes, otherwise the kind of
 *     the first rule broken.
 */
portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate(const char *value);

/**
 * True when portugal_numero_de_identificacao_fiscal_validate() returns
 * PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool portugal_numero_de_identificacao_fiscal_is_valid(const char *value);

/**
 * As portugal_numero_de_identificacao_fiscal_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS.
 * @param length The number of bytes.
 */
portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate_n(const char *value, size_t length);

/**
 * True when portugal_numero_de_identificacao_fiscal_validate_n() returns
 * PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool portugal_numero_de_identificacao_fiscal_is_valid_n(const char *value, size_t length);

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
size_t portugal_numero_de_identificacao_fiscal_compact(const char *value, char *out, size_t out_size);

/**
 * As portugal_numero_de_identificacao_fiscal_compact(), for a string given by its bytes and length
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
size_t portugal_numero_de_identificacao_fiscal_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as portugal_numero_de_identificacao_fiscal_validate() does and, when it is
 * valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK, and the empty string
 *              otherwise; NULL is rejected as PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS.
 * @return The same result as portugal_numero_de_identificacao_fiscal_validate().
 */
portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_parse(const char *value, portugal_numero_de_identificacao_fiscal_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK). It never
 * contains any part of the input.
 *
 * @param result A portugal_numero_de_identificacao_fiscal_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *portugal_numero_de_identificacao_fiscal_describe(portugal_numero_de_identificacao_fiscal_result result);

#ifdef __cplusplus
}
#endif

#endif /* PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_H */
