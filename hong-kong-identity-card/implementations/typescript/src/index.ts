/**
 * # Hong Kong Identity Card Number — Hong Kong
 *
 * Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).
 *
 * One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * **Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals,
 * clinics, banks, employers and government services.
 *
 * | | |
 * |---|---|
 * | Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
 * | Identifier | Hong Kong Identity Card Number |
 * | Native name | 香港身份證號碼 |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * ## Validation rules
 *
 * One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, HongKongIdentityCard } from "@publicprojects/hong-kong-identity-card-with-typescript";
 *
 * validate("A123456(3)"); // { valid: true }
 * HongKongIdentityCard.parse("A123456(3)").value; // "A1234563"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `hong-kong-identity-card`: same rules, same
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
 * - `"Date"`: never reported by this identifier.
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
 * Thrown by {@link HongKongIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     HongKongIdentityCard.parse("§123456(3)");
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
 * Validates a Hong Kong Identity Card Number (Hong Kong).
 *
 * One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
 * validate("A123456(3)"); // { valid: true }
 * validate("§123456(3)"); // { valid: false, error: "Characters" }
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
 * isValid("A123456(3)"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link HongKongIdentityCard} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("A123456(3)"); // "A1234563"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Hong Kong Identity Card Number (Hong Kong) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link HongKongIdentityCard.parse} and
 * {@link HongKongIdentityCard.tryParse}, and both validate first, so holding a `HongKongIdentityCard` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = HongKongIdentityCard.parse("A123456(3)");
 * id.value; // "A1234563"
 * String(id); // "A1234563"
 * JSON.stringify({ id }); // "{\"id\":\"A1234563\"}"
 * ```
 */
export class HongKongIdentityCard {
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
     * HongKongIdentityCard.parse("A123456(3)").value; // "A1234563"
     * ```
     */
    static parse(value: string): HongKongIdentityCard {
        const normalized = compactUnchecked(requireString(value, "HongKongIdentityCard.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new HongKongIdentityCard(normalized);
    }

    /**
     * Like {@link HongKongIdentityCard.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * HongKongIdentityCard.tryParse("§123456(3)"); // undefined
     * ```
     */
    static tryParse(value: string): HongKongIdentityCard | undefined {
        const normalized = compactUnchecked(requireString(value, "HongKongIdentityCard.tryParse"));
        return validateCompact(normalized) === null ? new HongKongIdentityCard(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof HongKongIdentityCard && this.#value === other.#value;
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
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) return "Characters";
    // The number of leading letters: one for most cards, two for some later series.
    const letters = (/^[A-Z]*/.exec(s)?.[0] ?? "").length;
    const last = s.slice(-1);
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    const shape =
        letters >= 1 &&
        letters <= 2 &&
        s.length === letters + 7 &&
        isDigits(s.slice(letters, letters + 6)) &&
        /^[0-9A]$/.test(last);
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) return s.length >= 8 && s.length <= 9 ? "Structure" : "Length";
    // Letter values: A is 10 through Z at 35.
    const letter = (c: number): number => c - 65 + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    const values = [letters === 1 ? 36 : letter(s.charCodeAt(0)), letter(s.charCodeAt(letters - 1))];
    // Then the six digits, giving eight values in all.
    values.push(...digitsOf(s.slice(letters, letters + 6)));
    // The eight values are weighted 9 down to 2 from the left.
    const sum = weightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    const n = 11 - (sum % 11);
    const expected = n === 11 ? "0" : n === 10 ? "A" : String(n);
    // The computed character must equal the last character, else Checksum.
    return expected === last ? null : "Checksum";
}
function compactUnchecked(value: string): string {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace(/[()]/g, "");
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

/** True when `s` is non-empty and every character is an ASCII digit or upper-case letter. */
function isUpperAlnum(s: string): boolean {
    return /^[0-9A-Z]+$/.test(s);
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
