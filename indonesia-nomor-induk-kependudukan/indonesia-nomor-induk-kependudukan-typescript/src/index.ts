/**
 * # Population Identification Number (NIK) — Indonesia
 *
 * Validate the Population Identification Number (NIK) of Indonesia (Nomor Induk Kependudukan
 * (NIK)).
 *
 * Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * **Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to
 * enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.
 *
 * | | |
 * |---|---|
 * | Country | Indonesia (Indonesia), ISO 3166 code `ID` |
 * | Identifier | Population Identification Number (NIK) |
 * | Native name | Nomor Induk Kependudukan (NIK) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * ## Validation rules
 *
 * Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a
 * woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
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
 * import { validate, IndonesiaNomorIndukKependudukan } from "@publicprojects/indonesia-nomor-induk-kependudukan-with-typescript";
 *
 * validate("3171 0145 0180 0001"); // { valid: true }
 * IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001").value; // "3171014501800001"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `indonesia-nomor-induk-kependudukan`: same
 * rules, same error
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
 * Thrown by {@link IndonesiaNomorIndukKependudukan.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     IndonesiaNomorIndukKependudukan.parse("§171 0145 0180 0001");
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
 * Validates a Population Identification Number (NIK) (Indonesia).
 *
 * Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a
 * woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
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
 * validate("3171 0145 0180 0001"); // { valid: true }
 * validate("§171 0145 0180 0001"); // { valid: false, error: "Characters" }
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
 * isValid("3171 0145 0180 0001"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link IndonesiaNomorIndukKependudukan} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("3171 0145 0180 0001"); // "3171014501800001"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Population Identification Number (NIK) (Indonesia) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link IndonesiaNomorIndukKependudukan.parse} and
 * {@link IndonesiaNomorIndukKependudukan.tryParse}, and both validate first, so holding a `IndonesiaNomorIndukKependudukan` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001");
 * id.value; // "3171014501800001"
 * String(id); // "3171014501800001"
 * JSON.stringify({ id }); // "{\"id\":\"3171014501800001\"}"
 * ```
 */
export class IndonesiaNomorIndukKependudukan {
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
     * IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001").value; // "3171014501800001"
     * ```
     */
    static parse(value: string): IndonesiaNomorIndukKependudukan {
        const normalized = compactUnchecked(requireString(value, "IndonesiaNomorIndukKependudukan.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new IndonesiaNomorIndukKependudukan(normalized);
    }

    /**
     * Like {@link IndonesiaNomorIndukKependudukan.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * IndonesiaNomorIndukKependudukan.tryParse("§171 0145 0180 0001"); // undefined
     * ```
     */
    static tryParse(value: string): IndonesiaNomorIndukKependudukan | undefined {
        const normalized = compactUnchecked(requireString(value, "IndonesiaNomorIndukKependudukan.tryParse"));
        return validateCompact(normalized) === null ? new IndonesiaNomorIndukKependudukan(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof IndonesiaNomorIndukKependudukan && this.#value === other.#value;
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
    // A NIK is sixteen digits.
    const e = checkDigits(s, [16]);
    if (e) return e;
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) return "Structure";
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    let day = field(s.slice(6, 8));
    if (day > 40) day -= 40;
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s.slice(8, 10)), day) ? null : "Date";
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
