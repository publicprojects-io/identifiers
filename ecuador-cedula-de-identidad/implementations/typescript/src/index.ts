/**
 * # Identity Card Number — Ecuador
 *
 * Validate the Identity Card Number of Ecuador (Cédula de Identidad).
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * **Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked
 * for by the IESS social-security institute, banks and government services.
 *
 * | | |
 * |---|---|
 * | Country | Ecuador (Ecuador), ISO 3166 code `EC` |
 * | Identifier | Identity Card Number |
 * | Native name | Cédula de Identidad |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * ## Validation rules
 *
 * Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
 * 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, EcuadorCedulaDeIdentidad } from "@publicprojects/ecuador-cedula-de-identidad-with-typescript";
 *
 * validate("1710034065"); // { valid: true }
 * EcuadorCedulaDeIdentidad.parse("1710034065").value; // "1710034065"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `ecuador-cedula-de-identidad`: same rules,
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
 * Thrown by {@link EcuadorCedulaDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     EcuadorCedulaDeIdentidad.parse("§710034065");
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
 * Validates a Identity Card Number (Ecuador).
 *
 * Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
 * 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1710034065"); // { valid: true }
 * validate("§710034065"); // { valid: false, error: "Characters" }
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
 * isValid("1710034065"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link EcuadorCedulaDeIdentidad} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("1710034065"); // "1710034065"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Identity Card Number (Ecuador) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link EcuadorCedulaDeIdentidad.parse} and
 * {@link EcuadorCedulaDeIdentidad.tryParse}, and both validate first, so holding a `EcuadorCedulaDeIdentidad` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = EcuadorCedulaDeIdentidad.parse("1710034065");
 * id.value; // "1710034065"
 * String(id); // "1710034065"
 * JSON.stringify({ id }); // "{\"id\":\"1710034065\"}"
 * ```
 */
export class EcuadorCedulaDeIdentidad {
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
     * EcuadorCedulaDeIdentidad.parse("1710034065").value; // "1710034065"
     * ```
     */
    static parse(value: string): EcuadorCedulaDeIdentidad {
        const normalized = compactUnchecked(requireString(value, "EcuadorCedulaDeIdentidad.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new EcuadorCedulaDeIdentidad(normalized);
    }

    /**
     * Like {@link EcuadorCedulaDeIdentidad.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * EcuadorCedulaDeIdentidad.tryParse("§710034065"); // undefined
     * ```
     */
    static tryParse(value: string): EcuadorCedulaDeIdentidad | undefined {
        const normalized = compactUnchecked(requireString(value, "EcuadorCedulaDeIdentidad.tryParse"));
        return validateCompact(normalized) === null ? new EcuadorCedulaDeIdentidad(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof EcuadorCedulaDeIdentidad && this.#value === other.#value;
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
    // A cédula is exactly ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    const d = digitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    const province = field(s.slice(0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province === 30) || (d[2] ?? 0) > 5) {
        return "Structure";
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    let sum = 0;
    d.slice(0, 9).forEach((n, i) => {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        const product = n * (i % 2 === 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    });
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - (sum % 10)) % 10 === d[9] ? null : "Checksum";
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
