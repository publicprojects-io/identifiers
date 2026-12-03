/**
 * # National Identification Number — Thailand
 *
 * Validate the National Identification Number of Thailand (เลขประจำตัวประชาชน (Lek Prajam Tua
 * Prachachon)).
 *
 * Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province
 * office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number;
 * digit 13 is a Modulus-11 check digit computed over the first twelve digits.
 *
 * **Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to
 * register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national
 * health-insurance system.
 *
 * | | |
 * |---|---|
 * | Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
 * | Identifier | National Identification Number |
 * | Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province
 * office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number;
 * digit 13 is a Modulus-11 check digit computed over the first twelve digits.
 *
 * ## Validation rules
 *
 * Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, PrathetThaiLekPrajamTuaPrachachon } from "@publicprojects/prathet-thai-lek-prajam-tua-prachachon-with-typescript";
 *
 * validate("1-1017-00203-51-4"); // { valid: true }
 * PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4").value; // "1101700203514"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `prathet-thai-lek-prajam-tua-prachachon`:
 * same rules, same error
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
 * - `"Date"`: never reported by this identifier.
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
 * Thrown by {@link PrathetThaiLekPrajamTuaPrachachon.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     PrathetThaiLekPrajamTuaPrachachon.parse("§-1017-00203-51-4");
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
 * Validates a National Identification Number (Thailand).
 *
 * Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1-1017-00203-51-4"); // { valid: true }
 * validate("§-1017-00203-51-4"); // { valid: false, error: "Characters" }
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
 * isValid("1-1017-00203-51-4"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link PrathetThaiLekPrajamTuaPrachachon} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("1-1017-00203-51-4"); // "1101700203514"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A National Identification Number (Thailand) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link PrathetThaiLekPrajamTuaPrachachon.parse} and
 * {@link PrathetThaiLekPrajamTuaPrachachon.tryParse}, and both validate first, so holding a `PrathetThaiLekPrajamTuaPrachachon` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4");
 * id.value; // "1101700203514"
 * String(id); // "1101700203514"
 * JSON.stringify({ id }); // "{\"id\":\"1101700203514\"}"
 * ```
 */
export class PrathetThaiLekPrajamTuaPrachachon {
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
     * PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4").value; // "1101700203514"
     * ```
     */
    static parse(value: string): PrathetThaiLekPrajamTuaPrachachon {
        const normalized = compactUnchecked(requireString(value, "PrathetThaiLekPrajamTuaPrachachon.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new PrathetThaiLekPrajamTuaPrachachon(normalized);
    }

    /**
     * Like {@link PrathetThaiLekPrajamTuaPrachachon.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * PrathetThaiLekPrajamTuaPrachachon.tryParse("§-1017-00203-51-4"); // undefined
     * ```
     */
    static tryParse(value: string): PrathetThaiLekPrajamTuaPrachachon | undefined {
        const normalized = compactUnchecked(requireString(value, "PrathetThaiLekPrajamTuaPrachachon.tryParse"));
        return validateCompact(normalized) === null ? new PrathetThaiLekPrajamTuaPrachachon(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof PrathetThaiLekPrajamTuaPrachachon && this.#value === other.#value;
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
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    const e = checkDigits(s, [13]);
    if (e) return e;
    const d = digitsOf(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    const sum = weightedSum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - (sum % 11)) % 10 === d[12] ? null : "Checksum";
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

/** The sum of each digit times its weight, over as many digits as both lists have. */
function weightedSum(digits: readonly number[], weights: readonly number[]): number {
    let sum = 0;
    const n = Math.min(digits.length, weights.length);
    for (let i = 0; i < n; i++) sum += (digits[i] as number) * (weights[i] as number);
    return sum;
}
