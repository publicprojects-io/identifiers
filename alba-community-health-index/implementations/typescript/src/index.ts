/**
 * # Community Health Index (CHI) Number — Scotland
 *
 * Validate the Community Health Index (CHI) Number of Scotland (Community Health Index (CHI)
 * Number).
 *
 * Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of
 * birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check
 * digit.
 *
 * **Where to find it:** Printed on the NHS Scotland medical card, prescriptions, GP correspondence,
 * hospital appointment letters, and the NHS Inform patient portal.
 *
 * | | |
 * |---|---|
 * | Country | Scotland (Alba), ISO 3166 code `GB-SCT` |
 * | Identifier | Community Health Index (CHI) Number |
 * | Native name | Community Health Index (CHI) Number |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even
 * female) + a Modulus-11 check digit.
 *
 * ## Validation rules
 *
 * Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always
 * allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights
 * 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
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
 * import { validate, AlbaCommunityHealthIndex } from "@publicprojects/alba-community-health-index-with-typescript";
 *
 * validate("010180 1238"); // { valid: true }
 * AlbaCommunityHealthIndex.parse("010180 1238").value; // "0101801238"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `alba-community-health-index`: same rules,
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
 * Thrown by {@link AlbaCommunityHealthIndex.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     AlbaCommunityHealthIndex.parse("§10180 1238");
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
 * Validates a Community Health Index (CHI) Number (Scotland).
 *
 * Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always
 * allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights
 * 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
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
 * validate("010180 1238"); // { valid: true }
 * validate("§10180 1238"); // { valid: false, error: "Characters" }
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
 * isValid("010180 1238"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link AlbaCommunityHealthIndex} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("010180 1238"); // "0101801238"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Community Health Index (CHI) Number (Scotland) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link AlbaCommunityHealthIndex.parse} and
 * {@link AlbaCommunityHealthIndex.tryParse}, and both validate first, so holding a `AlbaCommunityHealthIndex` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = AlbaCommunityHealthIndex.parse("010180 1238");
 * id.value; // "0101801238"
 * String(id); // "0101801238"
 * JSON.stringify({ id }); // "{\"id\":\"0101801238\"}"
 * ```
 */
export class AlbaCommunityHealthIndex {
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
     * AlbaCommunityHealthIndex.parse("010180 1238").value; // "0101801238"
     * ```
     */
    static parse(value: string): AlbaCommunityHealthIndex {
        const normalized = compactUnchecked(requireString(value, "AlbaCommunityHealthIndex.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new AlbaCommunityHealthIndex(normalized);
    }

    /**
     * Like {@link AlbaCommunityHealthIndex.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * AlbaCommunityHealthIndex.tryParse("§10180 1238"); // undefined
     * ```
     */
    static tryParse(value: string): AlbaCommunityHealthIndex | undefined {
        const normalized = compactUnchecked(requireString(value, "AlbaCommunityHealthIndex.tryParse"));
        return validateCompact(normalized) === null ? new AlbaCommunityHealthIndex(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof AlbaCommunityHealthIndex && this.#value === other.#value;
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
    // Only digits (else Characters), exactly ten of them (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!isMonthDay(field(s.slice(2, 4)), field(s.slice(0, 2)))) return "Date";
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    const d = digitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    const check = remainder === 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check === 10 || check !== d[9]) return "Checksum";
    // Date and check digit are both valid.
    return null;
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

/** The value of each character of an all-digit string. */
function digitsOf(s: string): number[] {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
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

/** The sum of each digit times its weight, over as many digits as both lists have. */
function weightedSum(digits: readonly number[], weights: readonly number[]): number {
    let sum = 0;
    const n = Math.min(digits.length, weights.length);
    for (let i = 0; i < n; i++) sum += (digits[i] as number) * (weights[i] as number);
    return sum;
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

/**
 * True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known.
 */
function isMonthDay(month: number, day: number): boolean {
    return isCalendarDate(2000, month, day);
}
