/**
 * # Personal Identification Number (PIN) — Kyrgyzstan
 *
 * Validate the Personal Identification Number (PIN) of Kyrgyzstan (Жеке идентификациялык номер /
 * Персональный идентификационный номер (ПИН)).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * **Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth
 * certificates; used as the tax number on tax and social-insurance documents.
 *
 * | | |
 * |---|---|
 * | Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
 * | Identifier | Personal Identification Number (PIN) |
 * | Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * ## Validation rules
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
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
 * import { validate, KyrgyzstanZhekeIdentifikatsiyalykNomer } from "@publicprojects/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-typescript";
 *
 * validate("21501199010012"); // { valid: true }
 * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value; // "21501199010012"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `kyrgyzstan-zheke-identifikatsiyalyk-nomer`: same rules, same error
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
 * Thrown by {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("§1501199010012");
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
 * Validates a Personal Identification Number (PIN) (Kyrgyzstan).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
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
 * validate("21501199010012"); // { valid: true }
 * validate("§1501199010012"); // { valid: false, error: "Characters" }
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
 * isValid("21501199010012"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link KyrgyzstanZhekeIdentifikatsiyalykNomer} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("21501199010012"); // "21501199010012"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Personal Identification Number (PIN) (Kyrgyzstan) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} and
 * {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse}, and both validate first, so holding a `KyrgyzstanZhekeIdentifikatsiyalykNomer` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012");
 * id.value; // "21501199010012"
 * String(id); // "21501199010012"
 * JSON.stringify({ id }); // "{\"id\":\"21501199010012\"}"
 * ```
 */
export class KyrgyzstanZhekeIdentifikatsiyalykNomer {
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
     * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value; // "21501199010012"
     * ```
     */
    static parse(value: string): KyrgyzstanZhekeIdentifikatsiyalykNomer {
        const normalized = compactUnchecked(requireString(value, "KyrgyzstanZhekeIdentifikatsiyalykNomer.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new KyrgyzstanZhekeIdentifikatsiyalykNomer(normalized);
    }

    /**
     * Like {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse("§1501199010012"); // undefined
     * ```
     */
    static tryParse(value: string): KyrgyzstanZhekeIdentifikatsiyalykNomer | undefined {
        const normalized = compactUnchecked(requireString(value, "KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse"));
        return validateCompact(normalized) === null ? new KyrgyzstanZhekeIdentifikatsiyalykNomer(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof KyrgyzstanZhekeIdentifikatsiyalykNomer && this.#value === other.#value;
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
    // A personal identification number (PIN) is fourteen digits.
    const e = checkDigits(s, [14]);
    if (e) return e;
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] === "1" || s[0] === "2")) return "Structure";
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return isCalendarDate(field(s.slice(5, 9)), field(s.slice(3, 5)), field(s.slice(1, 3))) ? null : "Date";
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
