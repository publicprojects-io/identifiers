/**
 * # Identity Card Number — Costa Rica
 *
 * Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona Física)).
 *
 * A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * **Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and
 * used for tax, banking and health services.
 *
 * | | |
 * |---|---|
 * | Country | Costa Rica (Costa Rica), ISO 3166 code `CR` |
 * | Identifier | Identity Card Number |
 * | Native name | Cédula de Identidad (Cédula de Persona Física) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * ## Validation rules
 *
 * A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, CostaRicaCedulaDeIdentidad } from "@publicprojects/costa-rica-cedula-de-identidad-with-javascript";
 *
 * validate("1-0613-0584"); // { valid: true }
 * CostaRicaCedulaDeIdentidad.parse("1-0613-0584").value; // "106130584"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `costa-rica-cedula-de-identidad`: same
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
 * Thrown by {@link CostaRicaCedulaDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     CostaRicaCedulaDeIdentidad.parse("§-0613-0584");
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
 * Validates a Identity Card Number (Costa Rica).
 *
 * A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * @example
 * ```js
 * validate("1-0613-0584"); // { valid: true }
 * validate("§-0613-0584"); // { valid: false, error: "Characters" }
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
 * isValid("1-0613-0584"); // true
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
 * The identifier as the validator reads it: separators removed (keeps nothing but digits; the
 * written form P-TTTT-AAAA is checked part by part); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link CostaRicaCedulaDeIdentidad} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("1-0613-0584"); // "106130584"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link CostaRicaCedulaDeIdentidad} constructor comes from this module. */
const CONSTRUCT = Symbol("CostaRicaCedulaDeIdentidad");

/**
 * A Identity Card Number (Costa Rica) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link CostaRicaCedulaDeIdentidad.parse} and
 * {@link CostaRicaCedulaDeIdentidad.tryParse}, and both validate first, so holding a `CostaRicaCedulaDeIdentidad` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = CostaRicaCedulaDeIdentidad.parse("1-0613-0584");
 * id.value; // "106130584"
 * String(id); // "106130584"
 * JSON.stringify({ id }); // "{\"id\":\"106130584\"}"
 * ```
 */
export class CostaRicaCedulaDeIdentidad {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link CostaRicaCedulaDeIdentidad.parse} or {@link CostaRicaCedulaDeIdentidad.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("CostaRicaCedulaDeIdentidad: use CostaRicaCedulaDeIdentidad.parse or CostaRicaCedulaDeIdentidad.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * CostaRicaCedulaDeIdentidad.parse("1-0613-0584").value; // "106130584"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {CostaRicaCedulaDeIdentidad} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "CostaRicaCedulaDeIdentidad.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new CostaRicaCedulaDeIdentidad(CONSTRUCT, normalized);
    }

    /**
     * Like {@link CostaRicaCedulaDeIdentidad.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * CostaRicaCedulaDeIdentidad.tryParse("§-0613-0584"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {CostaRicaCedulaDeIdentidad | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "CostaRicaCedulaDeIdentidad.tryParse"));
        return validateCompact(normalized) === null ? new CostaRicaCedulaDeIdentidad(CONSTRUCT, normalized) : undefined;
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
        return other instanceof CostaRicaCedulaDeIdentidad && this.#value === other.#value;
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
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    const e = checkDigits(s, [9, 10]);
    if (e) return e;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let t = s;
    if (t.length === 10) {
        if (!t.startsWith("0")) return "Structure";
        t = t.slice(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.startsWith("0") ? "Structure" : null;
}
/**
 * The compact form that is validated and stored; the same result as the Rust crate's `compact`.
 *
 * @param {string} value
 * @returns {string}
 */
function compactUnchecked(value) {
    // Trim white space as Rust's str::trim does (the Unicode White_Space set). This differs
    // from String.prototype.trim: Rust also trims U+0085 and does not trim U+FEFF.
    const trimmed = value.replace(
        /^[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+|[\t\n\v\f\r \u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000]+$/g,
        "",
    );
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const parts = trimmed.split("-");
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    const [province, volume, entry] = parts;
    if (
        parts.length === 3 &&
        province !== undefined &&
        volume !== undefined &&
        entry !== undefined &&
        parts.every((p) => isDigits(p)) &&
        province.length === 1 &&
        volume.length <= 4 &&
        entry.length <= 4
    ) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return province + volume.padStart(4, "0") + entry.padStart(4, "0");
    }
    // Any other written form: just remove separators and let validateCompact judge it.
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
