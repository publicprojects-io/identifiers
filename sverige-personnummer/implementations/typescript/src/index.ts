/**
 * # Personal Identity Number — Sweden
 *
 * Validate the Personal Identity Number of Sweden (Personnummer).
 *
 * National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
 * automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
 * is the individual serial number whose third digit is odd for males and even for females, and Q is
 * a Luhn check digit.
 *
 * **Where to find it:** Passports, national ID cards, driving licences, health-care cards,
 * payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).
 *
 * | | |
 * |---|---|
 * | Country | Sweden (Sverige), ISO 3166 code `SE` |
 * | Identifier | Personal Identity Number |
 * | Native name | Personnummer |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even
 * female), and Q a Luhn check digit.
 *
 * ## Validation rules
 *
 * Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, SverigePersonnummer } from "@publicprojects/sverige-personnummer-with-typescript";
 *
 * validate("811218-9876"); // { valid: true }
 * SverigePersonnummer.parse("811218-9876").value; // "8112189876"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `sverige-personnummer`: same rules, same
 * error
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
 * - `"Checksum"`: reported for the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 * - `"Date"`: reported for the embedded date of birth is not a real calendar date.
 * - `"Structure"`: never reported by this identifier.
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
 * Thrown by {@link SverigePersonnummer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     SverigePersonnummer.parse("§11218-9876");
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
 * Validates a Personal Identity Number (Sweden).
 *
 * Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("811218-9876"); // { valid: true }
 * validate("§11218-9876"); // { valid: false, error: "Characters" }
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
 * isValid("811218-9876"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link SverigePersonnummer} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("811218-9876"); // "8112189876"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Personal Identity Number (Sweden) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link SverigePersonnummer.parse} and
 * {@link SverigePersonnummer.tryParse}, and both validate first, so holding a `SverigePersonnummer` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = SverigePersonnummer.parse("811218-9876");
 * id.value; // "8112189876"
 * String(id); // "8112189876"
 * JSON.stringify({ id }); // "{\"id\":\"8112189876\"}"
 * ```
 */
export class SverigePersonnummer {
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
     * SverigePersonnummer.parse("811218-9876").value; // "8112189876"
     * ```
     */
    static parse(value: string): SverigePersonnummer {
        const normalized = compactUnchecked(requireString(value, "SverigePersonnummer.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new SverigePersonnummer(normalized);
    }

    /**
     * Like {@link SverigePersonnummer.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * SverigePersonnummer.tryParse("§11218-9876"); // undefined
     * ```
     */
    static tryParse(value: string): SverigePersonnummer | undefined {
        const normalized = compactUnchecked(requireString(value, "SverigePersonnummer.tryParse"));
        return validateCompact(normalized) === null ? new SverigePersonnummer(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof SverigePersonnummer && this.#value === other.#value;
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
    // Only digits (else Characters), ten or twelve of them (else Length).
    const e = checkDigits(s, [10, 12]);
    if (e) return e;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    const ten = s.length === 12 ? s.slice(2) : s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    const mm = field(ten.slice(2, 4));
    let dd = field(ten.slice(4, 6));
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) dd -= 60;
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    const dateOk =
        s.length === 12
            ? isCalendarDate(field(s.slice(0, 4)), mm, dd)
            : mm >= 1 && mm <= 12 && dd >= 1 && dd <= 31;
    // An impossible date is reported as Date.
    if (!dateOk) return "Date";
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return luhnValid(ten) ? null : "Checksum";
}
function compactUnchecked(value: string): string {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return stripSeparators(value).replaceAll("+", "");
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
function stripSeparators(value: string): string {
    return value.replace(/[ .\-/]/g, "");
}

/** True when `s` is non-empty and every character is an ASCII digit. */
function isDigits(s: string): boolean {
    return /^[0-9]+$/.test(s);
}

/**
 * Every character a digit (else `"Characters"`), and one of the allowed lengths (else
 * `"Length"`); `null` when both hold.
 */
function checkDigits(s: string, lengths: readonly number[]): ErrorKind | null {
    if (!isDigits(s)) return "Characters";
    if (!lengths.includes(s.length)) return "Length";
    return null;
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

/** True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1). */
function luhnValid(digits: string): boolean {
    if (!isDigits(digits)) return false;
    let sum = 0;
    for (let i = 0; i < digits.length; i++) {
        let d = digits.charCodeAt(digits.length - 1 - i) - 48;
        if (i % 2 === 1) {
            d *= 2;
            if (d > 9) d -= 9;
        }
        sum += d;
    }
    return sum % 10 === 0;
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
