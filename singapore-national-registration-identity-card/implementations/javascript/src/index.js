/**
 * # National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) — Singapore
 *
 * Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number
 * (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification
 * Number (FIN)).
 *
 * One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
 * foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
 * letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
 * products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
 * (10 - remainder) through a lookup table to a letter.
 *
 * **Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series
 * NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life
 * national health schemes.
 *
 * | | |
 * |---|---|
 * | Country | Singapore (Singapore), ISO 3166 code `SG` |
 * | Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M
 * for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by
 * multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for
 * a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder)
 * through a lookup table to a letter.
 *
 * ## Validation rules
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, SingaporeNationalRegistrationIdentityCard } from "@publicprojects/singapore-national-registration-identity-card-with-javascript";
 *
 * validate("S1234567D"); // { valid: true }
 * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value; // "S1234567D"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `singapore-national-registration-identity-card`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @module
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
 * - `"Characters"`: reported for a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: reported for too few or too many characters once separators are removed.
 * - `"Checksum"`: reported for the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 * - `"Date"`: never reported by this identifier.
 * - `"Structure"`: reported for a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * @typedef {"Characters" | "Length" | "Checksum" | "Date" | "Structure"} ErrorKind
 */

/**
 * The result of {@link validate}: valid, or invalid with the first rule broken.
 *
 * @typedef {{ readonly valid: true } | { readonly valid: false; readonly error: ErrorKind }} ValidationResult
 */

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```js
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 *
 * @type {Readonly<Record<ErrorKind, string>>}
 */
export const ERROR_MESSAGES = Object.freeze({
    Characters: "characters that cannot appear in this identifier",
    Length: "the wrong number of characters",
    Checksum: "the check digit or check letter does not match",
    Date: "an embedded date that is not a real calendar date",
    Structure: "a structural rule of the scheme is broken",
});

/**
 * Thrown by {@link SingaporeNationalRegistrationIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     SingaporeNationalRegistrationIdentityCard.parse("§1234567D");
 * } catch (error) {
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }
 * ```
 */
export class IdentifierError extends Error {
    /**
     * @param {ErrorKind} kind - The rule the value broke.
     */
    constructor(kind) {
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        /**
         * The rule the value broke.
         *
         * @readonly
         * @type {ErrorKind}
         */
        this.kind = kind;
    }
}

/**
 * The one valid result, shared because it carries no data.
 *
 * @type {ValidationResult}
 */
const VALID = Object.freeze({ valid: true });

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @param {unknown} value - The argument to check.
 * @param {string} name - The function name, for the error message.
 * @returns {string} The value, now known to be a string.
 * @throws {TypeError} when `value` is not a string.
 */
function requireString(value, name) {
    if (typeof value !== "string") {
        throw new TypeError(`${name}: expected a string, got ${typeof value}`);
    }
    return value;
}

/**
 * Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore).
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @example
 * ```js
 * validate("S1234567D"); // { valid: true }
 * validate("§1234567D"); // { valid: false, error: "Characters" }
 * ```
 *
 * @param {string} value - The identifier as typed or stored, with or without separators.
 * @returns {ValidationResult} `{ valid: true }`, or `{ valid: false, error }` naming the first
 *   rule broken. A valid value is well formed; it is not proof that the identifier was issued.
 * @throws {TypeError} when `value` is not a string.
 */
export function validate(value) {
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({ valid: false, error });
}

/**
 * True when {@link validate} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {@link validate} when the reason matters.
 *
 * @example
 * ```js
 * isValid("S1234567D"); // true
 * isValid(""); // false
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {boolean} Whether the identifier is well formed.
 * @throws {TypeError} when `value` is not a string.
 */
export function isValid(value) {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link SingaporeNationalRegistrationIdentityCard} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("S1234567D"); // "S1234567D"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link SingaporeNationalRegistrationIdentityCard} constructor comes from this module. */
const CONSTRUCT = Symbol("SingaporeNationalRegistrationIdentityCard");

/**
 * A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link SingaporeNationalRegistrationIdentityCard.parse} and
 * {@link SingaporeNationalRegistrationIdentityCard.tryParse}, and both validate first, so holding a `SingaporeNationalRegistrationIdentityCard` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D");
 * id.value; // "S1234567D"
 * String(id); // "S1234567D"
 * JSON.stringify({ id }); // "{\"id\":\"S1234567D\"}"
 * ```
 */
export class SingaporeNationalRegistrationIdentityCard {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link SingaporeNationalRegistrationIdentityCard.parse} or {@link SingaporeNationalRegistrationIdentityCard.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("SingaporeNationalRegistrationIdentityCard: use SingaporeNationalRegistrationIdentityCard.parse or SingaporeNationalRegistrationIdentityCard.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value; // "S1234567D"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {SingaporeNationalRegistrationIdentityCard} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "SingaporeNationalRegistrationIdentityCard.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new SingaporeNationalRegistrationIdentityCard(CONSTRUCT, normalized);
    }

    /**
     * Like {@link SingaporeNationalRegistrationIdentityCard.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * SingaporeNationalRegistrationIdentityCard.tryParse("§1234567D"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {SingaporeNationalRegistrationIdentityCard | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "SingaporeNationalRegistrationIdentityCard.tryParse"));
        return validateCompact(normalized) === null ? new SingaporeNationalRegistrationIdentityCard(CONSTRUCT, normalized) : undefined;
    }

    /**
     * The identifier in its {@link compact} form.
     *
     * @returns {string}
     */
    get value() {
        return this.#value;
    }

    /**
     * True when both hold the same identifier (compared in {@link compact} form).
     *
     * @param {unknown} other - The identifier to compare with.
     * @returns {boolean}
     */
    equals(other) {
        return other instanceof SingaporeNationalRegistrationIdentityCard && this.#value === other.#value;
    }

    /**
     * The {@link compact} form, without separators.
     *
     * @returns {string}
     */
    toString() {
        return this.#value;
    }

    /**
     * The {@link compact} form, so `JSON.stringify` writes the identifier as a string.
     *
     * @returns {string}
     */
    toJSON() {
        return this.#value;
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

/**
 * The scheme's rules, applied in order to the compact form: the first rule broken, or `null`
 * when every rule passes. Returns exactly what the Rust crate's `validate_compact` returns.
 *
 * @param {string} s
 * @returns {ErrorKind | null}
 */
function validateCompact(s) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length !== 9) return "Length";
    const first = s.charAt(0);
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!["S", "T", "F", "G"].includes(first) || !isDigits(s.slice(1, 8)) || !isUpper(s.charAt(8))) {
        return "Structure";
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const offset = first === "T" || first === "G" ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    const sum = weightedSum(digitsOf(s.slice(1, 8)), [2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const table = first === "S" || first === "T" ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table.charAt(sum % 11) === s.charAt(8) ? null : "Checksum";
}

/**
 * Separators removed; see the exported `compact`.
 *
 * @param {string} value
 * @returns {string}
 */
function compactUnchecked(value) {
    return stripSeparators(value);
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param {string} value
 * @returns {string}
 */
function stripSeparators(value) {
    return value.replace(/[ .\-/]/g, "");
}

/**
 * True when `s` is non-empty and every character is an ASCII digit.
 *
 * @param {string} s
 * @returns {boolean}
 */
function isDigits(s) {
    return /^[0-9]+$/.test(s);
}

/**
 * True when `s` is non-empty and every character is an ASCII upper-case letter.
 *
 * @param {string} s
 * @returns {boolean}
 */
function isUpper(s) {
    return /^[A-Z]+$/.test(s);
}

/**
 * True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
 *
 * @param {string} s
 * @returns {boolean}
 */
function isUpperAlnum(s) {
    return /^[0-9A-Z]+$/.test(s);
}

/**
 * The value of each character of an all-digit string.
 *
 * @param {string} s
 * @returns {number[]}
 */
function digitsOf(s) {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
}

/**
 * The sum of each digit times its weight, over as many digits as both lists have.
 *
 * @param {readonly number[]} digits
 * @param {readonly number[]} weights
 * @returns {number}
 */
function weightedSum(digits, weights) {
    let sum = 0;
    const n = Math.min(digits.length, weights.length);
    for (let i = 0; i < n; i++) sum += (digits[i] ?? 0) * (weights[i] ?? 0);
    return sum;
}
