/**
 * # Italian Fiscal Code (CF) — Italy
 *
 * Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
 *
 * Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
 * letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
 * for women), place of birth (4-character Belfiore code), and a final check letter. Example:
 * RSSMRA62B25E205I.
 *
 * **Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service
 * card), which carries the fiscal code on a magnetic stripe.
 *
 * | | |
 * |---|---|
 * | Country | Italy (Italia), ISO 3166 code `IT` |
 * | Identifier | Italian Fiscal Code (CF) |
 * | Native name | Codice Fiscale (CF) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth
 * and sex, 4 encoding place of birth, and 1 check character.
 *
 * ## Validation rules
 *
 * Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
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
 * import { validate, ItaliaCodiceFiscale } from "@publicprojects/italia-codice-fiscale-with-javascript";
 *
 * validate("RSSMRA85T10A562S"); // { valid: true }
 * ItaliaCodiceFiscale.parse("RSSMRA85T10A562S").value; // "RSSMRA85T10A562S"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `italia-codice-fiscale`: same rules, same
 * error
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
 * Thrown by {@link ItaliaCodiceFiscale.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {
 *     ItaliaCodiceFiscale.parse("§SSMRA85T10A562S");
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
 * Validates a Italian Fiscal Code (CF) (Italy).
 *
 * Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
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
 * validate("RSSMRA85T10A562S"); // { valid: true }
 * validate("§SSMRA85T10A562S"); // { valid: false, error: "Characters" }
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
 * isValid("RSSMRA85T10A562S"); // true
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
 * The identifier as the validator reads it: separators removed (removes spaces only); nothing else
 * is touched.
 *
 * {@link validate} calls this first, and {@link ItaliaCodiceFiscale} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact("RSSMRA85T10A562S"); // "RSSMRA85T10A562S"
 * ```
 *
 * @param {string} value - The identifier as typed or stored.
 * @returns {string} The compact form.
 * @throws {TypeError} when `value` is not a string.
 */
export function compact(value) {
    return compactUnchecked(requireString(value, "compact"));
}

/** Proves that a call to the {@link ItaliaCodiceFiscale} constructor comes from this module. */
const CONSTRUCT = Symbol("ItaliaCodiceFiscale");

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link ItaliaCodiceFiscale.parse} and
 * {@link ItaliaCodiceFiscale.tryParse}, and both validate first, so holding a `ItaliaCodiceFiscale` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S");
 * id.value; // "RSSMRA85T10A562S"
 * String(id); // "RSSMRA85T10A562S"
 * JSON.stringify({ id }); // "{\"id\":\"RSSMRA85T10A562S\"}"
 * ```
 */
export class ItaliaCodiceFiscale {
    /** @type {string} */
    #value;

    /**
     * Private: use {@link ItaliaCodiceFiscale.parse} or {@link ItaliaCodiceFiscale.tryParse}.
     *
     * @private
     * @param {symbol} token - The module's private construction token.
     * @param {string} value - The compact form of a valid identifier.
     * @throws {TypeError} when called from outside this module.
     */
    constructor(token, value) {
        if (token !== CONSTRUCT) {
            throw new TypeError("ItaliaCodiceFiscale: use ItaliaCodiceFiscale.parse or ItaliaCodiceFiscale.tryParse");
        }
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @example
     * ```js
     * ItaliaCodiceFiscale.parse("RSSMRA85T10A562S").value; // "RSSMRA85T10A562S"
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {ItaliaCodiceFiscale} The validated identifier.
     * @throws {IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws {TypeError} when `value` is not a string.
     */
    static parse(value) {
        const normalized = compactUnchecked(requireString(value, "ItaliaCodiceFiscale.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new ItaliaCodiceFiscale(CONSTRUCT, normalized);
    }

    /**
     * Like {@link ItaliaCodiceFiscale.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * ItaliaCodiceFiscale.tryParse("§SSMRA85T10A562S"); // undefined
     * ```
     *
     * @param {string} value - The identifier as typed or stored.
     * @returns {ItaliaCodiceFiscale | undefined} The validated identifier, or `undefined` when it is invalid.
     * @throws {TypeError} when `value` is not a string.
     */
    static tryParse(value) {
        const normalized = compactUnchecked(requireString(value, "ItaliaCodiceFiscale.tryParse"));
        return validateCompact(normalized) === null ? new ItaliaCodiceFiscale(CONSTRUCT, normalized) : undefined;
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
        return other instanceof ItaliaCodiceFiscale && this.#value === other.#value;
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
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    const OMOCODIA = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    const MONTHS = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    const ODD = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Always sixteen characters (else Length).
    if (s.length !== 16) return "Length";
    // Single characters by position (always present: the length is sixteen).
    /** @type {(i: number) => string} */
    const b = (i) => s.charAt(i);
    /** @type {(c: string) => boolean} */
    const isDigitChar = (c) => c >= "0" && c <= "9";
    /** @type {(c: string) => boolean} */
    const isUpperChar = (c) => c >= "A" && c <= "Z";
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    /** @type {(c: string) => boolean} */
    const numeric = (c) => isDigitChar(c) || OMOCODIA.includes(c);
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const shape =
        isUpper(s.slice(0, 6)) &&
        numeric(b(6)) &&
        numeric(b(7)) &&
        isUpperChar(b(8)) &&
        numeric(b(9)) &&
        numeric(b(10)) &&
        isUpperChar(b(11)) &&
        [...s.slice(12, 15)].every(numeric) &&
        isUpperChar(b(15));
    if (!shape) return "Structure";
    // Read a numeric position back as its digit, undoing any omocodia replacement.
    /** @type {(c: string) => number} */
    const digit = (c) => {
        const i = OMOCODIA.indexOf(c);
        return i >= 0 ? i : c.charCodeAt(0) - 48;
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const month = MONTHS.indexOf(b(8));
    if (month < 0) return "Date";
    // Positions 10-11 are the day of birth.
    let day = digit(b(9)) * 10 + digit(b(10));
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) day -= 40;
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!isMonthDay(month + 1, day)) return "Date";
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    let sum = 0;
    for (let i = 0; i < 15; i++) {
        const c = b(i);
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const value = isDigitChar(c) ? c.charCodeAt(0) - 48 : c.charCodeAt(0) - 65;
        sum += i % 2 === 0 ? (ODD[value] ?? 0) : value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return s.charCodeAt(15) - 65 === sum % 26 ? null : "Checksum";
}
/**
 * The compact form that is validated and stored; the same result as the Rust crate's `compact`.
 *
 * @param {string} value
 * @returns {string}
 */
function compactUnchecked(value) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replaceAll(" ", "");
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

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
