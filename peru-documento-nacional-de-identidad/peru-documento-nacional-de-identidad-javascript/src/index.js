/**
 * # National Identity Document (DNI) — Peru
 *
 * Validate the National Identity Document (DNI) of Peru (Documento Nacional de Identidad (DNI)).
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * **Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in
 * almost every dealing with the state, a bank or a health service.
 *
 * | | |
 * |---|---|
 * | Country | Peru (Perú), ISO 3166 code `PE` |
 * | Identifier | National Identity Document (DNI) |
 * | Native name | Documento Nacional de Identidad (DNI) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * ## Validation rules
 *
 * Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, PeruDocumentoNacionalDeIdentidad } from "@publicprojects/peru-documento-nacional-de-identidad-with-javascript";
 *
 * validate("10117410-2"); // { valid: true }
 * PeruDocumentoNacionalDeIdentidad.parse("10117410-2").value; // "101174102"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `peru-documento-nacional-de-identidad`:
 * same rules, same error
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
 * - `"Structure"`: never reported by this identifier.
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
 * Thrown by {@link PeruDocumentoNacionalDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     PeruDocumentoNacionalDeIdentidad.parse("§0117410-2");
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
 * Validates a National Identity Document (DNI) (Peru).
 *
 * Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @example
 * ```js
 * validate("10117410-2"); // { valid: true }
 * validate("§0117410-2"); // { valid: false, error: "Characters" }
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
 * isValid("10117410-2"); // true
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
 * {@link validate} calls this first, and {@link PeruDocumentoNacionalDeIdentidad} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("10117410-2"); // "101174102"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link PeruDocumentoNacionalDeIdentidad} constructor comes from this module. */
const CONSTRUCT = Symbol("PeruDocumentoNacionalDeIdentidad");

/**
 * A National Identity Document (DNI) (Peru) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link PeruDocumentoNacionalDeIdentidad.parse} and
 * {@link PeruDocumentoNacionalDeIdentidad.tryParse}, and both validate first, so holding a `PeruDocumentoNacionalDeIdentidad` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = PeruDocumentoNacionalDeIdentidad.parse("10117410-2");
 * id.value; // "101174102"
 * String(id); // "101174102"
 * JSON.stringify({ id }); // "{\"id\":\"101174102\"}"
 * ```
 */
export class PeruDocumentoNacionalDeIdentidad {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link PeruDocumentoNacionalDeIdentidad.parse} or {@link PeruDocumentoNacionalDeIdentidad.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("PeruDocumentoNacionalDeIdentidad: use PeruDocumentoNacionalDeIdentidad.parse or PeruDocumentoNacionalDeIdentidad.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * PeruDocumentoNacionalDeIdentidad.parse("10117410-2").value; // "101174102"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {PeruDocumentoNacionalDeIdentidad} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "PeruDocumentoNacionalDeIdentidad.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new PeruDocumentoNacionalDeIdentidad(CONSTRUCT, normalized);
    }

    /**
     * Like {@link PeruDocumentoNacionalDeIdentidad.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * PeruDocumentoNacionalDeIdentidad.tryParse("§0117410-2"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {PeruDocumentoNacionalDeIdentidad | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "PeruDocumentoNacionalDeIdentidad.tryParse"));
        return validateCompact(normalized) === null ? new PeruDocumentoNacionalDeIdentidad(CONSTRUCT, normalized) : undefined;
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
        return other instanceof PeruDocumentoNacionalDeIdentidad && this.#value === other.#value;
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
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) return "Characters";
    // Eight digits alone, or eight digits plus the check character.
    if (s.length !== 8 && s.length !== 9) return "Length";
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s.slice(0, 8))) return "Characters";
    // Without the optional check character there is nothing more to verify.
    if (s.length === 8) return null;
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    const r = weightedSum(digitsOf(s.slice(0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    const check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return "65432110987"[r] === check || "KJIHGFEDCBA"[r] === check ? null : "Checksum";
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
