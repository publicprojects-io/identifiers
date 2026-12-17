/**
 * # National Identification Number (Matricule) — Luxembourg
 *
 * Validate the National Identification Number (Matricule) of Luxembourg (Numéro d'Identification
 * Nationale (Matricule)).
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * **Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de
 * la sécurité sociale) health-insurance registration, tax, and social-security records.
 *
 * | | |
 * |---|---|
 * | Country | Luxembourg (Luxembourg), ISO 3166 code `LU` |
 * | Identifier | National Identification Number (Matricule) |
 * | Native name | Numéro d'Identification Nationale (Matricule) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * ## Validation rules
 *
 * Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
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
 * import { validate, LuxembourgMatricule } from "@publicprojects/luxembourg-matricule-with-typescript";
 *
 * validate("1893 1201 05732"); // { valid: true }
 * LuxembourgMatricule.parse("1893 1201 05732").value; // "1893120105732"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `luxembourg-matricule`: same rules, same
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
 * Thrown by {@link LuxembourgMatricule.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     LuxembourgMatricule.parse("§893 1201 05732");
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
 * Validates a National Identification Number (Matricule) (Luxembourg).
 *
 * Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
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
 * validate("1893 1201 05732"); // { valid: true }
 * validate("§893 1201 05732"); // { valid: false, error: "Characters" }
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
 * isValid("1893 1201 05732"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link LuxembourgMatricule} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("1893 1201 05732"); // "1893120105732"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A National Identification Number (Matricule) (Luxembourg) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link LuxembourgMatricule.parse} and
 * {@link LuxembourgMatricule.tryParse}, and both validate first, so holding a `LuxembourgMatricule` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = LuxembourgMatricule.parse("1893 1201 05732");
 * id.value; // "1893120105732"
 * String(id); // "1893120105732"
 * JSON.stringify({ id }); // "{\"id\":\"1893120105732\"}"
 * ```
 */
export class LuxembourgMatricule {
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
     * LuxembourgMatricule.parse("1893 1201 05732").value; // "1893120105732"
     * ```
     */
    static parse(value: string): LuxembourgMatricule {
        const normalized = compactUnchecked(requireString(value, "LuxembourgMatricule.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new LuxembourgMatricule(normalized);
    }

    /**
     * Like {@link LuxembourgMatricule.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * LuxembourgMatricule.tryParse("§893 1201 05732"); // undefined
     * ```
     */
    static tryParse(value: string): LuxembourgMatricule | undefined {
        const normalized = compactUnchecked(requireString(value, "LuxembourgMatricule.tryParse"));
        return validateCompact(normalized) === null ? new LuxembourgMatricule(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof LuxembourgMatricule && this.#value === other.#value;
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
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!isCalendarDate(field(s.slice(0, 4)), field(s.slice(4, 6)), field(s.slice(6, 8)))) {
        return "Date";
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    const luhn = luhnValid(s.slice(0, 12));
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    const verhoeff = verhoeffValid(s.slice(0, 11) + s.slice(12));
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? null : "Checksum";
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

/** True when `digits` (check digit last) passes the Verhoeff check. */
function verhoeffValid(digits: string): boolean {
    const D = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ];
    const P = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ];
    if (!isDigits(digits)) return false;
    let c = 0;
    for (let i = 0; i < digits.length; i++) {
        const d = digits.charCodeAt(digits.length - 1 - i) - 48;
        c = (D[c] as number[])[(P[i % 8] as number[])[d] as number] as number;
    }
    return c === 0;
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
