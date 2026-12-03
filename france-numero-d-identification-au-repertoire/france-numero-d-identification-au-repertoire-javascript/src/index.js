/**
 * # French Social Security Number (NIR) — France
 *
 * Validate the French Social Security Number (NIR) of France (Numéro d'Identification au Répertoire
 * (NIR)).
 *
 * Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * **Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health
 * portal, France Connect, and pension correspondence.
 *
 * | | |
 * |---|---|
 * | Country | France (France), ISO 3166 code `FR` |
 * | Identifier | French Social Security Number (NIR) |
 * | Native name | Numéro d'Identification au Répertoire (NIR) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month,
 * department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check
 * key.
 *
 * ## Validation rules
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * import { validate, FranceNumeroDIdentificationAuRepertoire } from "@publicprojects/france-numero-d-identification-au-repertoire-with-javascript";
 *
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value; // "255081416802538"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `france-numero-d-identification-au-repertoire`: same rules, same error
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
 * Thrown by {@link FranceNumeroDIdentificationAuRepertoire.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     FranceNumeroDIdentificationAuRepertoire.parse("§ 55 08 14 168 025 38");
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
 * Validates a French Social Security Number (NIR) (France).
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * validate("§ 55 08 14 168 025 38"); // { valid: false, error: "Characters" }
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
 * isValid("2 55 08 14 168 025 38"); // true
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
 * The identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's
 * 2A and 2B must be upper case); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link FranceNumeroDIdentificationAuRepertoire} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("2 55 08 14 168 025 38"); // "255081416802538"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link FranceNumeroDIdentificationAuRepertoire} constructor comes from this module. */
const CONSTRUCT = Symbol("FranceNumeroDIdentificationAuRepertoire");

/**
 * A French Social Security Number (NIR) (France) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link FranceNumeroDIdentificationAuRepertoire.parse} and
 * {@link FranceNumeroDIdentificationAuRepertoire.tryParse}, and both validate first, so holding a `FranceNumeroDIdentificationAuRepertoire` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38");
 * id.value; // "255081416802538"
 * String(id); // "255081416802538"
 * JSON.stringify({ id }); // "{\"id\":\"255081416802538\"}"
 * ```
 */
export class FranceNumeroDIdentificationAuRepertoire {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link FranceNumeroDIdentificationAuRepertoire.parse} or {@link FranceNumeroDIdentificationAuRepertoire.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("FranceNumeroDIdentificationAuRepertoire: use FranceNumeroDIdentificationAuRepertoire.parse or FranceNumeroDIdentificationAuRepertoire.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value; // "255081416802538"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {FranceNumeroDIdentificationAuRepertoire} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "FranceNumeroDIdentificationAuRepertoire.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new FranceNumeroDIdentificationAuRepertoire(CONSTRUCT, normalized);
    }

    /**
     * Like {@link FranceNumeroDIdentificationAuRepertoire.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * FranceNumeroDIdentificationAuRepertoire.tryParse("§ 55 08 14 168 025 38"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {FranceNumeroDIdentificationAuRepertoire | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "FranceNumeroDIdentificationAuRepertoire.tryParse"));
        return validateCompact(normalized) === null ? new FranceNumeroDIdentificationAuRepertoire(CONSTRUCT, normalized) : undefined;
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
        return other instanceof FranceNumeroDIdentificationAuRepertoire && this.#value === other.#value;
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
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (!/^[0-9AB]+$/.test(s)) return "Characters";
    // Thirteen-character body plus a two-digit key.
    if (s.length !== 15) return "Length";
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s.slice(5, 7);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !isDigits(s.slice(0, 5)) ||
        !(isDigits(department) || department === "2A" || department === "2B") ||
        !isDigits(s.slice(7))
    ) {
        return "Structure";
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    const body = s.slice(0, 13).replaceAll("2A", "19").replaceAll("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - modulo(body, 97) === number(s.slice(13)) ? null : "Checksum";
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
 * `digits` (an all-digit string) modulo `n`, digit by digit, so a long number stays exact.
 *
 * @param {string} digits
 * @param {number} n
 * @returns {number}
 */
function modulo(digits, n) {
    let r = 0;
    for (let i = 0; i < digits.length; i++) r = (r * 10 + (digits.charCodeAt(i) - 48)) % n;
    return r;
}
