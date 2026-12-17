/**
 * # Unique Population Registry Code (CURP) — Mexico
 *
 * Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
 * Población (CURP)).
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each of the first surname, second surname, and given name; then a disambiguating character and a
 * trailing check digit. Required to register with IMSS, ISSSTE, and other public health
 * institutions.
 *
 * **Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity
 * documents including the INE voter card and (for minors) birth certificates.
 *
 * | | |
 * |---|---|
 * | Country | Mexico (México), ISO 3166 code `MX` |
 * | Identifier | Unique Population Registry Code (CURP) |
 * | Native name | Clave Única de Registro de Población (CURP) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each surname and the given name; then a disambiguating character and a trailing check digit.
 *
 * ## Validation rules
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
 * import { validate, MexicoClaveUnicaDeRegistroDePoblacion } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-typescript";
 *
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value; // "GODE561231HDFRRN00"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `mexico-clave-unica-de-registro-de-poblacion`: same rules, same error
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
 * Thrown by {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00");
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
 * Validates a Unique Population Registry Code (CURP) (Mexico).
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * validate("§ODE561231HDFRRN00"); // { valid: false, error: "Characters" }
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
 * isValid("GODE561231HDFRRN00"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link MexicoClaveUnicaDeRegistroDePoblacion} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("GODE561231HDFRRN00"); // "GODE561231HDFRRN00"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} and
 * {@link MexicoClaveUnicaDeRegistroDePoblacion.tryParse}, and both validate first, so holding a `MexicoClaveUnicaDeRegistroDePoblacion` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
 * id.value; // "GODE561231HDFRRN00"
 * String(id); // "GODE561231HDFRRN00"
 * JSON.stringify({ id }); // "{\"id\":\"GODE561231HDFRRN00\"}"
 * ```
 */
export class MexicoClaveUnicaDeRegistroDePoblacion {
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
     * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value; // "GODE561231HDFRRN00"
     * ```
     */
    static parse(value: string): MexicoClaveUnicaDeRegistroDePoblacion {
        const normalized = compactUnchecked(requireString(value, "MexicoClaveUnicaDeRegistroDePoblacion.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new MexicoClaveUnicaDeRegistroDePoblacion(normalized);
    }

    /**
     * Like {@link MexicoClaveUnicaDeRegistroDePoblacion.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * MexicoClaveUnicaDeRegistroDePoblacion.tryParse("§ODE561231HDFRRN00"); // undefined
     * ```
     */
    static tryParse(value: string): MexicoClaveUnicaDeRegistroDePoblacion | undefined {
        const normalized = compactUnchecked(requireString(value, "MexicoClaveUnicaDeRegistroDePoblacion.tryParse"));
        return validateCompact(normalized) === null ? new MexicoClaveUnicaDeRegistroDePoblacion(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof MexicoClaveUnicaDeRegistroDePoblacion && this.#value === other.#value;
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
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    const chars = [...s];
    if (chars.length === 0 || !chars.every((c) => /^[0-9A-Z]$/.test(c) || c === "Ñ")) {
        return "Characters";
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (chars.length !== 18) return "Length";
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.includes("Ñ")) return "Structure";
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    const shape =
        isUpper(s.slice(0, 4)) &&
        isDigits(s.slice(4, 10)) &&
        ["H", "M", "X"].includes(s.charAt(10)) &&
        isUpper(s.slice(11, 16)) &&
        isUpperAlnum(s.slice(16, 17)) &&
        isDigits(s.slice(17, 18));
    // A character of the right kind in the wrong place is Structure.
    if (!shape) return "Structure";
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.slice(6, 8)), field(s.slice(8, 10)))) return "Date";
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    const value = (c: number): number => {
        if (c >= 48 && c <= 57) return c - 48;
        if (c >= 65 && c <= 78) return c - 65 + 10;
        return c - 65 + 11;
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum = 0;
    for (let i = 0; i < 17; i++) sum += value(s.charCodeAt(i)) * (18 - i);
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - (sum % 10)) % 10 === s.charCodeAt(17) - 48 ? null : "Checksum";
}
function compactUnchecked(value: string): string {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** True when `s` is non-empty and every character is an ASCII digit. */
function isDigits(s: string): boolean {
    return /^[0-9]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII upper-case letter. */
function isUpper(s: string): boolean {
    return /^[A-Z]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII digit or upper-case letter. */
function isUpperAlnum(s: string): boolean {
    return /^[0-9A-Z]+$/.test(s);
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
