/**
 * # Unique Labour Identification Code (CUIL) — Argentina
 *
 * Validate the Unique Labour Identification Code (CUIL) of Argentina (Código Único de
 * Identificación Laboral (CUIL)).
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * **Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to
 * register with an obra social (health-insurance fund) and for all employment and pension records.
 *
 * | | |
 * |---|---|
 * | Country | Argentina (Argentina), ISO 3166 code `AR` |
 * | Identifier | Unique Labour Identification Code (CUIL) |
 * | Native name | Código Único de Identificación Laboral (CUIL) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * ## Validation rules
 *
 * Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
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
 * import { validate, ArgentinaCodigoUnicoDeIdentificacionLaboral } from "@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-javascript";
 *
 * validate("20-12345678-6"); // { valid: true }
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6").value; // "20123456786"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `argentina-codigo-unico-de-identificacion-laboral`: same rules, same error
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
 * Thrown by {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6");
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
 * Validates a Unique Labour Identification Code (CUIL) (Argentina).
 *
 * Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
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
 * validate("20-12345678-6"); // { valid: true }
 * validate("§0-12345678-6"); // { valid: false, error: "Characters" }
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
 * isValid("20-12345678-6"); // true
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
 * {@link validate} calls this first, and {@link ArgentinaCodigoUnicoDeIdentificacionLaboral} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("20-12345678-6"); // "20123456786"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link ArgentinaCodigoUnicoDeIdentificacionLaboral} constructor comes from this module. */
const CONSTRUCT = Symbol("ArgentinaCodigoUnicoDeIdentificacionLaboral");

/**
 * A Unique Labour Identification Code (CUIL) (Argentina) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse} and
 * {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse}, and both validate first, so holding a `ArgentinaCodigoUnicoDeIdentificacionLaboral` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6");
 * id.value; // "20123456786"
 * String(id); // "20123456786"
 * JSON.stringify({ id }); // "{\"id\":\"20123456786\"}"
 * ```
 */
export class ArgentinaCodigoUnicoDeIdentificacionLaboral {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse} or {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("ArgentinaCodigoUnicoDeIdentificacionLaboral: use ArgentinaCodigoUnicoDeIdentificacionLaboral.parse or ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6").value; // "20123456786"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {ArgentinaCodigoUnicoDeIdentificacionLaboral} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "ArgentinaCodigoUnicoDeIdentificacionLaboral.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new ArgentinaCodigoUnicoDeIdentificacionLaboral(CONSTRUCT, normalized);
    }

    /**
     * Like {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("§0-12345678-6"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {ArgentinaCodigoUnicoDeIdentificacionLaboral | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse"));
        return validateCompact(normalized) === null ? new ArgentinaCodigoUnicoDeIdentificacionLaboral(CONSTRUCT, normalized) : undefined;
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
        return other instanceof ArgentinaCodigoUnicoDeIdentificacionLaboral && this.#value === other.#value;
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
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!["20", "23", "24", "27", "30", "33", "34"].includes(s.slice(0, 2))) return "Structure";
    const d = digitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    const n = 11 - (weightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    const check = n === 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check !== 10 && check === d[10] ? null : "Checksum";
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
