/**
 * # Tax Identification Number (NIF) — Portugal
 *
 * Validate the Tax Identification Number (NIF) of Portugal (Número de Identificação Fiscal (NIF)).
 *
 * Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes
 * the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to
 * withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71
 * non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated
 * by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders
 * (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents
 * without permanent establishment; 99 civil societies without legal personality.
 *
 * **Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil
 * identification number), tax invoices, employer/contract documents, and the Portal das Finanças.
 *
 * | | |
 * |---|---|
 * | Country | Portugal (Portugal), ISO 3166 code `PT` |
 * | Identifier | Tax Identification Number (NIF) |
 * | Native name | Número de Identificação Fiscal (NIF) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident
 * citizen, 5 legal person, etc.).
 *
 * ## Validation rules
 *
 * Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10
 * or 11.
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
 * import { validate, PortugalNumeroDeIdentificacaoFiscal } from "@publicprojects/portugal-numero-de-identificacao-fiscal-with-javascript";
 *
 * validate("123456789"); // { valid: true }
 * PortugalNumeroDeIdentificacaoFiscal.parse("123456789").value; // "123456789"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `portugal-numero-de-identificacao-fiscal`:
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
 * Thrown by {@link PortugalNumeroDeIdentificacaoFiscal.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     PortugalNumeroDeIdentificacaoFiscal.parse("§23456789");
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
 * Validates a Tax Identification Number (NIF) (Portugal).
 *
 * Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10
 * or 11.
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
 * validate("123456789"); // { valid: true }
 * validate("§23456789"); // { valid: false, error: "Characters" }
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
 * isValid("123456789"); // true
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
 * {@link validate} calls this first, and {@link PortugalNumeroDeIdentificacaoFiscal} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("123456789"); // "123456789"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link PortugalNumeroDeIdentificacaoFiscal} constructor comes from this module. */
const CONSTRUCT = Symbol("PortugalNumeroDeIdentificacaoFiscal");

/**
 * A Tax Identification Number (NIF) (Portugal) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link PortugalNumeroDeIdentificacaoFiscal.parse} and
 * {@link PortugalNumeroDeIdentificacaoFiscal.tryParse}, and both validate first, so holding a `PortugalNumeroDeIdentificacaoFiscal` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = PortugalNumeroDeIdentificacaoFiscal.parse("123456789");
 * id.value; // "123456789"
 * String(id); // "123456789"
 * JSON.stringify({ id }); // "{\"id\":\"123456789\"}"
 * ```
 */
export class PortugalNumeroDeIdentificacaoFiscal {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link PortugalNumeroDeIdentificacaoFiscal.parse} or {@link PortugalNumeroDeIdentificacaoFiscal.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("PortugalNumeroDeIdentificacaoFiscal: use PortugalNumeroDeIdentificacaoFiscal.parse or PortugalNumeroDeIdentificacaoFiscal.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * PortugalNumeroDeIdentificacaoFiscal.parse("123456789").value; // "123456789"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {PortugalNumeroDeIdentificacaoFiscal} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "PortugalNumeroDeIdentificacaoFiscal.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new PortugalNumeroDeIdentificacaoFiscal(CONSTRUCT, normalized);
    }

    /**
     * Like {@link PortugalNumeroDeIdentificacaoFiscal.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * PortugalNumeroDeIdentificacaoFiscal.tryParse("§23456789"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {PortugalNumeroDeIdentificacaoFiscal | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "PortugalNumeroDeIdentificacaoFiscal.tryParse"));
        return validateCompact(normalized) === null ? new PortugalNumeroDeIdentificacaoFiscal(CONSTRUCT, normalized) : undefined;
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
        return other instanceof PortugalNumeroDeIdentificacaoFiscal && this.#value === other.#value;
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
    // Only digits (else Characters), exactly nine (else Length).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // Digit values: d[0..8] the number, d[8] the check digit.
    const d = digitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    const check = 11 - (weightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11);
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) === d[8] ? null : "Checksum";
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
 * Every character a digit (else `"Characters"`), and one of the allowed lengths (else
 * `"Length"`); `null` when both hold.
 *
 * @param {string} s
 * @param {readonly number[]} lengths
 * @returns {ErrorKind | null}
 */
function checkDigits(s, lengths) {
    if (!isDigits(s)) return "Characters";
    if (!lengths.includes(s.length)) return "Length";
    return null;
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
