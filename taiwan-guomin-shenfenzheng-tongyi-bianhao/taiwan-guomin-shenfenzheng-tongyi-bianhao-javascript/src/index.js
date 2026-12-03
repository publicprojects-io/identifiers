/**
 * # National Identification Card Number — Taiwan
 *
 * Validate the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī
 * Biānhào)).
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * **Where to find it:** Printed on the National Identification Card (國民身分證) and used for National
 * Health Insurance, banking, tax filing and household registration.
 *
 * | | |
 * |---|---|
 * | Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
 * | Identifier | National Identification Card Number |
 * | Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * ## Validation rules
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
 * import { validate, TaiwanGuominShenfenzhengTongyiBianhao } from "@publicprojects/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-javascript";
 *
 * validate("A123456789"); // { valid: true }
 * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value; // "A123456789"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `taiwan-guomin-shenfenzheng-tongyi-bianhao`: same rules, same error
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
 * Thrown by {@link TaiwanGuominShenfenzhengTongyiBianhao.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789");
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
 * Validates a National Identification Card Number (Taiwan).
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
 * validate("A123456789"); // { valid: true }
 * validate("§123456789"); // { valid: false, error: "Characters" }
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
 * isValid("A123456789"); // true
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
 * {@link validate} calls this first, and {@link TaiwanGuominShenfenzhengTongyiBianhao} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("A123456789"); // "A123456789"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link TaiwanGuominShenfenzhengTongyiBianhao} constructor comes from this module. */
const CONSTRUCT = Symbol("TaiwanGuominShenfenzhengTongyiBianhao");

/**
 * A National Identification Card Number (Taiwan) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link TaiwanGuominShenfenzhengTongyiBianhao.parse} and
 * {@link TaiwanGuominShenfenzhengTongyiBianhao.tryParse}, and both validate first, so holding a `TaiwanGuominShenfenzhengTongyiBianhao` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789");
 * id.value; // "A123456789"
 * String(id); // "A123456789"
 * JSON.stringify({ id }); // "{\"id\":\"A123456789\"}"
 * ```
 */
export class TaiwanGuominShenfenzhengTongyiBianhao {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link TaiwanGuominShenfenzhengTongyiBianhao.parse} or {@link TaiwanGuominShenfenzhengTongyiBianhao.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("TaiwanGuominShenfenzhengTongyiBianhao: use TaiwanGuominShenfenzhengTongyiBianhao.parse or TaiwanGuominShenfenzhengTongyiBianhao.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value; // "A123456789"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {TaiwanGuominShenfenzhengTongyiBianhao} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "TaiwanGuominShenfenzhengTongyiBianhao.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new TaiwanGuominShenfenzhengTongyiBianhao(CONSTRUCT, normalized);
    }

    /**
     * Like {@link TaiwanGuominShenfenzhengTongyiBianhao.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * TaiwanGuominShenfenzhengTongyiBianhao.tryParse("§123456789"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {TaiwanGuominShenfenzhengTongyiBianhao | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "TaiwanGuominShenfenzhengTongyiBianhao.tryParse"));
        return validateCompact(normalized) === null ? new TaiwanGuominShenfenzhengTongyiBianhao(CONSTRUCT, normalized) : undefined;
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
        return other instanceof TaiwanGuominShenfenzhengTongyiBianhao && this.#value === other.#value;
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
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // One letter and nine digits: ten characters.
    if (s.length !== 10) return "Length";
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isUpper(s.charAt(0)) || !["1", "2", "8", "9"].includes(s.charAt(1)) || !isDigits(s.slice(1))) {
        return "Structure";
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const d = digitsOf(s.slice(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum =
        Math.floor(code / 10) + (code % 10) * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + (d[8] ?? 0);
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 === 0 ? null : "Checksum";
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
