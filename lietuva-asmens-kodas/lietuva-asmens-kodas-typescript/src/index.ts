/**
 * # Personal Code — Lithuania
 *
 * Validate the Personal Code of Lithuania (Asmens kodas (AK)).
 *
 * Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in
 * the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth;
 * NNN is a serial number; and C is a Modulus-11 check digit.
 *
 * **Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence,
 * residence permit, and most government correspondence.
 *
 * | | |
 * |---|---|
 * | Country | Lithuania (Lietuva), ISO 3166 code `LT` |
 * | Identifier | Personal Code |
 * | Native name | Asmens kodas (AK) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD
 * is the date of birth, NNN is a serial, C is the check digit.
 *
 * ## Validation rules
 *
 * Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the
 * 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass
 * Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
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
 * ```ts
 * import { validate, LietuvaAsmensKodas } from "@publicprojects/lietuva-asmens-kodas-with-typescript";
 *
 * validate("33309240064"); // { valid: true }
 * LietuvaAsmensKodas.parse("33309240064").value; // "33309240064"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `lietuva-asmens-kodas`: same rules, same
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
 * Thrown by {@link LietuvaAsmensKodas.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     LietuvaAsmensKodas.parse("§3309240064");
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
 * Validates a Personal Code (Lithuania).
 *
 * Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the
 * 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass
 * Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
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
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("33309240064"); // { valid: true }
 * validate("§3309240064"); // { valid: false, error: "Characters" }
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
 * isValid("33309240064"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link LietuvaAsmensKodas} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("33309240064"); // "33309240064"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Personal Code (Lithuania) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link LietuvaAsmensKodas.parse} and
 * {@link LietuvaAsmensKodas.tryParse}, and both validate first, so holding a `LietuvaAsmensKodas` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = LietuvaAsmensKodas.parse("33309240064");
 * id.value; // "33309240064"
 * String(id); // "33309240064"
 * JSON.stringify({ id }); // "{\"id\":\"33309240064\"}"
 * ```
 */
export class LietuvaAsmensKodas {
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
     * LietuvaAsmensKodas.parse("33309240064").value; // "33309240064"
     * ```
     */
    static parse(value: string): LietuvaAsmensKodas {
        const normalized = compactUnchecked(requireString(value, "LietuvaAsmensKodas.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new LietuvaAsmensKodas(normalized);
    }

    /**
     * Like {@link LietuvaAsmensKodas.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * LietuvaAsmensKodas.tryParse("§3309240064"); // undefined
     * ```
     */
    static tryParse(value: string): LietuvaAsmensKodas | undefined {
        const normalized = compactUnchecked(requireString(value, "LietuvaAsmensKodas.tryParse"));
        return validateCompact(normalized) === null ? new LietuvaAsmensKodas(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof LietuvaAsmensKodas && this.#value === other.#value;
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
    // Only digits (else Characters), exactly eleven (else Length).
    const e = checkDigits(s, [11]);
    if (e) return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    const d = digitsOf(s);
    const first = d[0] ?? 0;
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (first < 1 || first > 6) return "Structure";
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    const century = 1800 + Math.floor((first - 1) / 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s.slice(1, 3)), field(s.slice(3, 5)), field(s.slice(5, 7)))) {
        return "Date";
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    let check = weightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check === 10) {
        check = weightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check === 10) check = 0;
    }
    // The eleventh digit must match; otherwise Checksum.
    return check === d[10] ? null : "Checksum";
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
