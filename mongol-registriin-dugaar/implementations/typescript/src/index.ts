/**
 * # Civil Registration Number — Mongolia
 *
 * Validate the Civil Registration Number of Mongolia (Регистрийн дугаар (Registriin dugaar)).
 *
 * Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
 * birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
 * even female) and a control digit whose algorithm is not published.
 *
 * **Where to find it:** Printed on the Mongolian citizen identity card, passport and birth
 * certificate, and on tax receipts.
 *
 * | | |
 * |---|---|
 * | Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
 * | Identifier | Civil Registration Number |
 * | Native name | Регистрийн дугаар (Registriin dugaar) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
 * birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
 * even female) and a control digit whose algorithm is not published.
 *
 * ## Validation rules
 *
 * Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
 * date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd
 * male, even female) and a control digit whose algorithm is not published.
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
 * ```ts
 * import { validate, MongolRegistriinDugaar } from "@publicprojects/mongol-registriin-dugaar-with-typescript";
 *
 * validate("УБ90010112"); // { valid: true }
 * MongolRegistriinDugaar.parse("УБ90010112").value; // "УБ90010112"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `mongol-registriin-dugaar`: same rules,
 * same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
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
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```ts
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 */
export const ERROR_MESSAGES: Readonly<Record<ErrorKind, string>> = Object.freeze({
    Characters: "characters that cannot appear in this identifier",
    Length: "the wrong number of characters",
    Checksum: "the check digit or check letter does not match",
    Date: "an embedded date that is not a real calendar date",
    Structure: "a structural rule of the scheme is broken",
});

/**
 * The result of {@link validate}: valid, or invalid with the first rule broken.
 */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * Thrown by {@link MongolRegistriinDugaar.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     MongolRegistriinDugaar.parse("§Б90010112");
 * } catch (error) {
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }
 * ```
 */
export class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;

    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind) {
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        this.kind = kind;
    }
}

/** The one valid result, shared because it carries no data. */
const VALID: ValidationResult = Object.freeze({ valid: true });

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @throws TypeError when `value` is not a string.
 */
function requireString(value: unknown, name: string): string {
    if (typeof value !== "string") {
        throw new TypeError(`${name}: expected a string, got ${typeof value}`);
    }
    return value;
}

/**
 * Validates a Civil Registration Number (Mongolia).
 *
 * Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
 * date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd
 * male, even female) and a control digit whose algorithm is not published.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("УБ90010112"); // { valid: true }
 * validate("§Б90010112"); // { valid: false, error: "Characters" }
 * ```
 */
export function validate(value: string): ValidationResult {
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({ valid: false, error });
}

/**
 * True when {@link validate} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {@link validate} when the reason matters.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * isValid("УБ90010112"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link MongolRegistriinDugaar} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("УБ90010112"); // "УБ90010112"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Civil Registration Number (Mongolia) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link MongolRegistriinDugaar.parse} and
 * {@link MongolRegistriinDugaar.tryParse}, and both validate first, so holding a `MongolRegistriinDugaar` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = MongolRegistriinDugaar.parse("УБ90010112");
 * id.value; // "УБ90010112"
 * String(id); // "УБ90010112"
 * JSON.stringify({ id }); // "{\"id\":\"УБ90010112\"}"
 * ```
 */
export class MongolRegistriinDugaar {
    readonly #value: string;

    private constructor(value: string) {
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @param value - The identifier as typed or stored.
     * @returns The validated identifier.
     * @throws {@link IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * MongolRegistriinDugaar.parse("УБ90010112").value; // "УБ90010112"
     * ```
     */
    static parse(value: string): MongolRegistriinDugaar {
        const normalized = compactUnchecked(requireString(value, "MongolRegistriinDugaar.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new MongolRegistriinDugaar(normalized);
    }

    /**
     * Like {@link MongolRegistriinDugaar.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * MongolRegistriinDugaar.tryParse("§Б90010112"); // undefined
     * ```
     */
    static tryParse(value: string): MongolRegistriinDugaar | undefined {
        const normalized = compactUnchecked(requireString(value, "MongolRegistriinDugaar.tryParse"));
        return validateCompact(normalized) === null ? new MongolRegistriinDugaar(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof MongolRegistriinDugaar && this.#value === other.#value;
    }

    /** The {@link compact} form, without separators. */
    toString(): string {
        return this.#value;
    }

    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string {
        return this.#value;
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

function validateCompact(s: string): ErrorKind | null {
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    // One code point is a letter when it is one of the 35 (all single UTF-16 code units).
    const letter = (c: string): boolean => c.length === 1 && LETTERS.includes(c);
    // One code point is an ASCII digit.
    const digit = (c: string): boolean => c.length === 1 && c >= "0" && c <= "9";
    // Split into code points, as Rust's chars do.
    const chars = [...s];
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (chars.length === 0 || !chars.every((c) => digit(c) || letter(c))) return "Characters";
    // Two letters and eight digits: ten characters (not UTF-16 units), else Length.
    if (chars.length !== 10) return "Length";
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(letter(chars[0] ?? "") && letter(chars[1] ?? "") && chars.slice(2).every(digit))) return "Structure";
    // The eight digits, now ASCII, so string positions are character positions.
    const d = chars.slice(2).join("");
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let month = field(d.slice(2, 4));
    let year = 1900 + field(d.slice(0, 2));
    if (month > 20) {
        year = 2000 + field(d.slice(0, 2));
        month -= 20;
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return isCalendarDate(year, month, field(d.slice(4, 6))) ? null : "Date";
}

/** Separators removed; see the exported `compact`. */
function compactUnchecked(value: string): string {
    return stripSeparators(value);
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
function stripSeparators(value: string): string {
    return value.replace(/[ .\-/]/g, "");
}

/** The decimal value of an all-digit string (callers keep it under 16 digits); large input saturates at 2^64. */
function number(s: string): number {
    let n = 0;
    for (let i = 0; i < s.length; i++) n = Math.min(n * 10 + (s.charCodeAt(i) - 48), 2 ** 64);
    return n;
}

/** The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1. */
function field(s: string): number {
    return Math.min(number(s), 4294967295);
}

/** True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
function isCalendarDate(year: number, month: number, day: number): boolean {
    const leap = (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
    let last: number;
    if ([1, 3, 5, 7, 8, 10, 12].includes(month)) last = 31;
    else if ([4, 6, 9, 11].includes(month)) last = 30;
    else if (month === 2) last = leap ? 29 : 28;
    else return false;
    return day >= 1 && day <= last;
}
