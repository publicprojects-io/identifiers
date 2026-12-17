/**
 * # Lithuanian Passport Number — Lithuania
 *
 * Validate the Lithuanian Passport Number of Lithuania (Pasas).
 *
 * Eight-digit passport-document number printed on the Lithuanian passport (the same document number
 * form is also used on the national ID card).
 *
 * **Where to find it:** Lithuanian passport (Pasas) and national ID card issued by the Migration
 * Department.
 *
 * | | |
 * |---|---|
 * | Country | Lithuania (Lietuva), ISO 3166 code `LT` |
 * | Identifier | Lithuanian Passport Number |
 * | Native name | Pasas |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 8-digit passport or identity card number.
 *
 * ## Validation rules
 *
 * Eight digits, for a passport or an identity card. No check digit is published.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, LietuvaPasas } from "@publicprojects/lietuva-pasas-with-javascript";
 *
 * validate("12345678"); // { valid: true }
 * LietuvaPasas.parse("12345678").value; // "12345678"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `lietuva-pasas`: same rules, same error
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
 * Thrown by {@link LietuvaPasas.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Lithuanian Passport Number (Lithuania): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("12345678"); // { valid: true }
 * validate("§2345678"); // { valid: false, error: "Characters" }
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
 * compact("12345678"); // "12345678"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Lithuanian Passport Number (Lithuania) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link LietuvaPasas.parse} or {@link LietuvaPasas.tryParse}.
 */
export declare class LietuvaPasas {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): LietuvaPasas;
    /**
     * Like {@link LietuvaPasas.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): LietuvaPasas | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
