/**
 * # Israeli Identity Number — Israel
 *
 * Validate the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10. Every resident registers with
 * a Kupat Cholim (statutory health fund) against this number.
 *
 * **Where to find it:** Printed on the Teudat Zehut identity card and required to register with a
 * Kupat Cholim (health fund) under Israel's National Health Insurance Law.
 *
 * | | |
 * |---|---|
 * | Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
 * | Identifier | Israeli Identity Number |
 * | Native name | תעודת זהות (Teudat Zehut) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10.
 *
 * ## Validation rules
 *
 * Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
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
 * import { validate, YisraelTeudatZehut } from "@publicprojects/yisrael-teudat-zehut-with-typescript";
 *
 * validate("000000018"); // { valid: true }
 * YisraelTeudatZehut.parse("000000018").value; // "000000018"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `yisrael-teudat-zehut`: same rules, same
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
 * Thrown by {@link YisraelTeudatZehut.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     YisraelTeudatZehut.parse("§00000018");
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
 * Validates a Israeli Identity Number (Israel).
 *
 * Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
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
 * validate("000000018"); // { valid: true }
 * validate("§00000018"); // { valid: false, error: "Characters" }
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
 * isValid("000000018"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link YisraelTeudatZehut} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("000000018"); // "000000018"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Israeli Identity Number (Israel) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link YisraelTeudatZehut.parse} and
 * {@link YisraelTeudatZehut.tryParse}, and both validate first, so holding a `YisraelTeudatZehut` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = YisraelTeudatZehut.parse("000000018");
 * id.value; // "000000018"
 * String(id); // "000000018"
 * JSON.stringify({ id }); // "{\"id\":\"000000018\"}"
 * ```
 */
export class YisraelTeudatZehut {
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
     * YisraelTeudatZehut.parse("000000018").value; // "000000018"
     * ```
     */
    static parse(value: string): YisraelTeudatZehut {
        const normalized = compactUnchecked(requireString(value, "YisraelTeudatZehut.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new YisraelTeudatZehut(normalized);
    }

    /**
     * Like {@link YisraelTeudatZehut.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * YisraelTeudatZehut.tryParse("§00000018"); // undefined
     * ```
     */
    static tryParse(value: string): YisraelTeudatZehut | undefined {
        const normalized = compactUnchecked(requireString(value, "YisraelTeudatZehut.tryParse"));
        return validateCompact(normalized) === null ? new YisraelTeudatZehut(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof YisraelTeudatZehut && this.#value === other.#value;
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
    // The full nine-digit form, including leading zeros, is required.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    let total = 0;
    digitsOf(s).forEach((n, i) => {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        const product = n * (i % 2 === 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    });
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 === 0 ? null : "Checksum";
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
