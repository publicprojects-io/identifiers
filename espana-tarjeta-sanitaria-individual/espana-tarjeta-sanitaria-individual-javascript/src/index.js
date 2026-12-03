/**
 * # Individual Health Card (TSI) — Spain
 *
 * Validate the Individual Health Card (TSI) of Spain (Tarjeta Sanitaria Individual (TSI)).
 *
 * Individual health card issued by the autonomous regional health administrations and INGESA,
 * linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de
 * Salud) and valid throughout Spain's National Health System.
 *
 * **Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health
 * service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.
 *
 * | | |
 * |---|---|
 * | Country | Spain (España), ISO 3166 code `ES` |
 * | Identifier | Individual Health Card (TSI) |
 * | Native name | Tarjeta Sanitaria Individual (TSI) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS
 * code is 16 characters).
 *
 * ## Validation rules
 *
 * Upper-case letters and digits. Each regional health service issues its own layout (the national
 * CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is
 * published, so only the characters and a length of 8 to 16 are checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, EspanaTarjetaSanitariaIndividual } from "@publicprojects/espana-tarjeta-sanitaria-individual-with-javascript";
 *
 * validate("BBBB12345678"); // { valid: true }
 * EspanaTarjetaSanitariaIndividual.parse("BBBB12345678").value; // "BBBB12345678"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `espana-tarjeta-sanitaria-individual`: same
 * rules, same error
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
 * Thrown by {@link EspanaTarjetaSanitariaIndividual.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     EspanaTarjetaSanitariaIndividual.parse("§BBB12345678");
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
 * Validates a Individual Health Card (TSI) (Spain).
 *
 * Upper-case letters and digits. Each regional health service issues its own layout (the national
 * CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is
 * published, so only the characters and a length of 8 to 16 are checked.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * @example
 * ```js
 * validate("BBBB12345678"); // { valid: true }
 * validate("§BBB12345678"); // { valid: false, error: "Characters" }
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
 * isValid("BBBB12345678"); // true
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
 * {@link validate} calls this first, and {@link EspanaTarjetaSanitariaIndividual} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("BBBB12345678"); // "BBBB12345678"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link EspanaTarjetaSanitariaIndividual} constructor comes from this module. */
const CONSTRUCT = Symbol("EspanaTarjetaSanitariaIndividual");

/**
 * A Individual Health Card (TSI) (Spain) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link EspanaTarjetaSanitariaIndividual.parse} and
 * {@link EspanaTarjetaSanitariaIndividual.tryParse}, and both validate first, so holding a `EspanaTarjetaSanitariaIndividual` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = EspanaTarjetaSanitariaIndividual.parse("BBBB12345678");
 * id.value; // "BBBB12345678"
 * String(id); // "BBBB12345678"
 * JSON.stringify({ id }); // "{\"id\":\"BBBB12345678\"}"
 * ```
 */
export class EspanaTarjetaSanitariaIndividual {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link EspanaTarjetaSanitariaIndividual.parse} or {@link EspanaTarjetaSanitariaIndividual.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("EspanaTarjetaSanitariaIndividual: use EspanaTarjetaSanitariaIndividual.parse or EspanaTarjetaSanitariaIndividual.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * EspanaTarjetaSanitariaIndividual.parse("BBBB12345678").value; // "BBBB12345678"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {EspanaTarjetaSanitariaIndividual} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "EspanaTarjetaSanitariaIndividual.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new EspanaTarjetaSanitariaIndividual(CONSTRUCT, normalized);
    }

    /**
     * Like {@link EspanaTarjetaSanitariaIndividual.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * EspanaTarjetaSanitariaIndividual.tryParse("§BBB12345678"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {EspanaTarjetaSanitariaIndividual | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "EspanaTarjetaSanitariaIndividual.tryParse"));
        return validateCompact(normalized) === null ? new EspanaTarjetaSanitariaIndividual(CONSTRUCT, normalized) : undefined;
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
        return other instanceof EspanaTarjetaSanitariaIndividual && this.#value === other.#value;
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
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) return "Characters";
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.length >= 8 && s.length <= 16 ? null : "Length";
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
 * True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
 *
 * @param {string} s
 * @returns {boolean}
 */
function isUpperAlnum(s) {
    return /^[0-9A-Z]+$/.test(s);
}
