/**
 * # Unique Population Registry Code (CURP) — Mexico
 *
 * Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
 * Población (CURP)).
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each of the first surname, second surname, and given name; then a disambiguating character and a
 * trailing check digit. Required to register with IMSS, ISSSTE, and other public health
 * institutions.
 *
 * **Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity
 * documents including the INE voter card and (for minors) birth certificates.
 *
 * | | |
 * |---|---|
 * | Country | Mexico (México), ISO 3166 code `MX` |
 * | Identifier | Unique Population Registry Code (CURP) |
 * | Native name | Clave Única de Registro de Población (CURP) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each surname and the given name; then a disambiguating character and a trailing check digit.
 *
 * ## Validation rules
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, MexicoClaveUnicaDeRegistroDePoblacion } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";
 *
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value; // "GODE561231HDFRRN00"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `mexico-clave-unica-de-registro-de-poblacion`: same rules, same error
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
 * Thrown by {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00");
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
 * Validates a Unique Population Registry Code (CURP) (Mexico).
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @example
 * ```js
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * validate("§ODE561231HDFRRN00"); // { valid: false, error: "Characters" }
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
 * isValid("GODE561231HDFRRN00"); // true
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
 * The identifier as the validator reads it: separators removed (none; the value is taken exactly as
 * given); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link MexicoClaveUnicaDeRegistroDePoblacion} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("GODE561231HDFRRN00"); // "GODE561231HDFRRN00"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link MexicoClaveUnicaDeRegistroDePoblacion} constructor comes from this module. */
const CONSTRUCT = Symbol("MexicoClaveUnicaDeRegistroDePoblacion");

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} and
 * {@link MexicoClaveUnicaDeRegistroDePoblacion.tryParse}, and both validate first, so holding a `MexicoClaveUnicaDeRegistroDePoblacion` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
 * id.value; // "GODE561231HDFRRN00"
 * String(id); // "GODE561231HDFRRN00"
 * JSON.stringify({ id }); // "{\"id\":\"GODE561231HDFRRN00\"}"
 * ```
 */
export class MexicoClaveUnicaDeRegistroDePoblacion {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} or {@link MexicoClaveUnicaDeRegistroDePoblacion.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("MexicoClaveUnicaDeRegistroDePoblacion: use MexicoClaveUnicaDeRegistroDePoblacion.parse or MexicoClaveUnicaDeRegistroDePoblacion.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value; // "GODE561231HDFRRN00"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {MexicoClaveUnicaDeRegistroDePoblacion} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "MexicoClaveUnicaDeRegistroDePoblacion.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new MexicoClaveUnicaDeRegistroDePoblacion(CONSTRUCT, normalized);
    }

    /**
     * Like {@link MexicoClaveUnicaDeRegistroDePoblacion.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * MexicoClaveUnicaDeRegistroDePoblacion.tryParse("§ODE561231HDFRRN00"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {MexicoClaveUnicaDeRegistroDePoblacion | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "MexicoClaveUnicaDeRegistroDePoblacion.tryParse"));
        return validateCompact(normalized) === null ? new MexicoClaveUnicaDeRegistroDePoblacion(CONSTRUCT, normalized) : undefined;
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
        return other instanceof MexicoClaveUnicaDeRegistroDePoblacion && this.#value === other.#value;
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
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    const chars = [...s];
    if (chars.length === 0 || !chars.every((c) => /^[0-9A-Z]$/.test(c) || c === "Ñ")) {
        return "Characters";
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (chars.length !== 18) return "Length";
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.includes("Ñ")) return "Structure";
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const shape =
        isUpper(s.slice(0, 4)) &&
        isDigits(s.slice(4, 10)) &&
        ["H", "M", "X"].includes(s.charAt(10)) &&
        isUpper(s.slice(11, 16)) &&
        isUpperAlnum(s.slice(16, 17)) &&
        isDigits(s.slice(17, 18));
    // A character of the right kind in the wrong place is Structure.
    if (!shape) return "Structure";
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(6, 8)), field(s.slice(8, 10)))) return "Date";
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    /** @type {(c: number) => number} */
    const value = (c) => {
        if (c >= 48 && c <= 57) return c - 48;
        if (c >= 65 && c <= 78) return c - 65 + 10;
        return c - 65 + 11;
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum = 0;
    for (let i = 0; i < 17; i++) sum += value(s.charCodeAt(i)) * (18 - i);
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - (sum % 10)) % 10 === s.charCodeAt(17) - 48 ? null : "Checksum";
}
/**
 * The compact form that is validated and stored; the same result as the Rust crate's `compact`.
 *
 * @param {string} value
 * @returns {string}
 */
function compactUnchecked(value) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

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

/**
 * True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 *
 * @param {number} month
 * @param {number} day
 * @returns {boolean}
 */
function isMonthDay(month, day) {
    return isCalendarDate(2000, month, day);
}
