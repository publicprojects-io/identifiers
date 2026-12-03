/**
 * # Resident Registration Number (RRN) — South Korea
 *
 * Validate the Resident Registration Number (RRN) of South Korea (주민등록번호 (Jumin Deungnok Beonho)).
 *
 * Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
 * the seventh digit encodes sex and birth century; digits eight through eleven encode place of
 * registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
 * the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this
 * number.
 *
 * **Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for
 * enrolling in National Health Insurance, banking, and most administrative services.
 *
 * | | |
 * |---|---|
 * | Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
 * | Identifier | Resident Registration Number (RRN) |
 * | Native name | 주민등록번호 (Jumin Deungnok Beonho) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
 * the seventh digit encodes sex and birth century; digits eight through eleven encode place of
 * registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
 * the preceding twelve.
 *
 * ## Validation rules
 *
 * Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
 * 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
 * digit, so the old check is not applied: only the date.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, HangukJuminDeungnokBeonho } from "@publicprojects/hanguk-jumin-deungnok-beonho-with-javascript";
 *
 * validate("800101-1234567"); // { valid: true }
 * HangukJuminDeungnokBeonho.parse("800101-1234567").value; // "8001011234567"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `hanguk-jumin-deungnok-beonho`: same rules,
 * same error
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
 * - `"Checksum"`: never reported by this identifier.
 * - `"Date"`: reported for the embedded date of birth is not a real calendar date.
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
 * Thrown by {@link HangukJuminDeungnokBeonho.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     HangukJuminDeungnokBeonho.parse("§00101-1234567");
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
 * Validates a Resident Registration Number (RRN) (South Korea).
 *
 * Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
 * 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
 * digit, so the old check is not applied: only the date.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * @example
 * ```js
 * validate("800101-1234567"); // { valid: true }
 * validate("§00101-1234567"); // { valid: false, error: "Characters" }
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
 * isValid("800101-1234567"); // true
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
 * {@link validate} calls this first, and {@link HangukJuminDeungnokBeonho} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("800101-1234567"); // "8001011234567"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link HangukJuminDeungnokBeonho} constructor comes from this module. */
const CONSTRUCT = Symbol("HangukJuminDeungnokBeonho");

/**
 * A Resident Registration Number (RRN) (South Korea) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link HangukJuminDeungnokBeonho.parse} and
 * {@link HangukJuminDeungnokBeonho.tryParse}, and both validate first, so holding a `HangukJuminDeungnokBeonho` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = HangukJuminDeungnokBeonho.parse("800101-1234567");
 * id.value; // "8001011234567"
 * String(id); // "8001011234567"
 * JSON.stringify({ id }); // "{\"id\":\"8001011234567\"}"
 * ```
 */
export class HangukJuminDeungnokBeonho {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link HangukJuminDeungnokBeonho.parse} or {@link HangukJuminDeungnokBeonho.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("HangukJuminDeungnokBeonho: use HangukJuminDeungnokBeonho.parse or HangukJuminDeungnokBeonho.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * HangukJuminDeungnokBeonho.parse("800101-1234567").value; // "8001011234567"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {HangukJuminDeungnokBeonho} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "HangukJuminDeungnokBeonho.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new HangukJuminDeungnokBeonho(CONSTRUCT, normalized);
    }

    /**
     * Like {@link HangukJuminDeungnokBeonho.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * HangukJuminDeungnokBeonho.tryParse("§00101-1234567"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {HangukJuminDeungnokBeonho | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "HangukJuminDeungnokBeonho.tryParse"));
        return validateCompact(normalized) === null ? new HangukJuminDeungnokBeonho(CONSTRUCT, normalized) : undefined;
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
        return other instanceof HangukJuminDeungnokBeonho && this.#value === other.#value;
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
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century;
    switch (s[6]) {
        case "9":
        case "0":
            century = 1800;
            break;
        case "1":
        case "2":
        case "5":
        case "6":
            century = 1900;
            break;
        default:
            century = 2000;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    return isCalendarDate(century + field(s.slice(0, 2)), field(s.slice(2, 4)), field(s.slice(4, 6))) ? null : "Date";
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
 * The decimal value of an all-digit string (callers keep it under 16 digits, where it is
 * exact). Like the Rust `u64`, a value too large saturates, here at 2^64, so it never becomes
 * `Infinity`.
 *
 * @param {string} s
 * @returns {number}
 */
function number(s) {
    let n = 0;
    for (let i = 0; i < s.length; i++) n = Math.min(n * 10 + (s.charCodeAt(i) - 48), 2 ** 64);
    return n;
}

/**
 * The decimal value of a short all-digit field (a day, a month, a year). Like the Rust `u32`, a
 * value too large saturates at 2^32 - 1.
 *
 * @param {string} s
 * @returns {number}
 */
function field(s) {
    return Math.min(number(s), 4294967295);
}

/**
 * True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
 *
 * @param {number} year
 * @param {number} month
 * @param {number} day
 * @returns {boolean}
 */
function isCalendarDate(year, month, day) {
    const leap = (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
    let last;
    if ([1, 3, 5, 7, 8, 10, 12].includes(month)) last = 31;
    else if ([4, 6, 9, 11].includes(month)) last = 30;
    else if (month === 2) last = leap ? 29 : 28;
    else return false;
    return day >= 1 && day <= last;
}
