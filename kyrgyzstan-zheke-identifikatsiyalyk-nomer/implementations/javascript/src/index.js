/**
 * # Personal Identification Number (PIN) — Kyrgyzstan
 *
 * Validate the Personal Identification Number (PIN) of Kyrgyzstan (Жеке идентификациялык номер /
 * Персональный идентификационный номер (ПИН)).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * **Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth
 * certificates; used as the tax number on tax and social-insurance documents.
 *
 * | | |
 * |---|---|
 * | Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
 * | Identifier | Personal Identification Number (PIN) |
 * | Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * ## Validation rules
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, KyrgyzstanZhekeIdentifikatsiyalykNomer } from "@publicprojects/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-javascript";
 *
 * validate("21501199010012"); // { valid: true }
 * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value; // "21501199010012"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `kyrgyzstan-zheke-identifikatsiyalyk-nomer`: same rules, same error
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
 * Thrown by {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("§1501199010012");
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
 * Validates a Personal Identification Number (PIN) (Kyrgyzstan).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * @example
 * ```js
 * validate("21501199010012"); // { valid: true }
 * validate("§1501199010012"); // { valid: false, error: "Characters" }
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
 * isValid("21501199010012"); // true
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
 * {@link validate} calls this first, and {@link KyrgyzstanZhekeIdentifikatsiyalykNomer} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("21501199010012"); // "21501199010012"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link KyrgyzstanZhekeIdentifikatsiyalykNomer} constructor comes from this module. */
const CONSTRUCT = Symbol("KyrgyzstanZhekeIdentifikatsiyalykNomer");

/**
 * A Personal Identification Number (PIN) (Kyrgyzstan) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} and
 * {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse}, and both validate first, so holding a `KyrgyzstanZhekeIdentifikatsiyalykNomer` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012");
 * id.value; // "21501199010012"
 * String(id); // "21501199010012"
 * JSON.stringify({ id }); // "{\"id\":\"21501199010012\"}"
 * ```
 */
export class KyrgyzstanZhekeIdentifikatsiyalykNomer {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} or {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("KyrgyzstanZhekeIdentifikatsiyalykNomer: use KyrgyzstanZhekeIdentifikatsiyalykNomer.parse or KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value; // "21501199010012"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {KyrgyzstanZhekeIdentifikatsiyalykNomer} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "KyrgyzstanZhekeIdentifikatsiyalykNomer.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new KyrgyzstanZhekeIdentifikatsiyalykNomer(CONSTRUCT, normalized);
    }

    /**
     * Like {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse("§1501199010012"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {KyrgyzstanZhekeIdentifikatsiyalykNomer | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse"));
        return validateCompact(normalized) === null ? new KyrgyzstanZhekeIdentifikatsiyalykNomer(CONSTRUCT, normalized) : undefined;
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
        return other instanceof KyrgyzstanZhekeIdentifikatsiyalykNomer && this.#value === other.#value;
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
    // A personal identification number (PIN) is fourteen digits.
    const e = checkDigits(s, [14]);
    if (e) return e;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return isCalendarDate(field(s.slice(5, 9)), field(s.slice(3, 5)), field(s.slice(1, 3))) ? null : "Date";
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
