/**
 * # Turkish Republic Identity Number — Turkey
 *
 * Validate the Turkish Republic Identity Number of Turkey (T.C. Kimlik Numarası).
 *
 * Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits
 * 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the
 * sum of the first ten digits. The eleventh digit is always even.
 *
 * **Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and
 * required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for
 * health coverage.
 *
 * | | |
 * |---|---|
 * | Country | Turkey (Türkiye), ISO 3166 code `TR` |
 * | Identifier | Turkish Republic Identity Number |
 * | Native name | T.C. Kimlik Numarası |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits
 * 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the
 * sum of the first ten digits. The eleventh digit is always even.
 *
 * ## Validation rules
 *
 * Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus
 * (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.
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
 * ```js
 * import { validate, TurkiyeTcKimlikNumarasi } from "@publicprojects/turkiye-tc-kimlik-numarasi-with-javascript";
 *
 * validate("10000000146"); // { valid: true }
 * TurkiyeTcKimlikNumarasi.parse("10000000146").value; // "10000000146"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `turkiye-tc-kimlik-numarasi`: same rules,
 * same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link TurkiyeTcKimlikNumarasi.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Turkish Republic Identity Number (Turkey): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("10000000146"); // { valid: true }
 * validate("§0000000146"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("10000000146"); // "10000000146"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Turkish Republic Identity Number (Turkey) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link TurkiyeTcKimlikNumarasi.parse} or {@link TurkiyeTcKimlikNumarasi.tryParse}.
 */
export declare class TurkiyeTcKimlikNumarasi {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): TurkiyeTcKimlikNumarasi;
    /**
     * Like {@link TurkiyeTcKimlikNumarasi.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): TurkiyeTcKimlikNumarasi | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
