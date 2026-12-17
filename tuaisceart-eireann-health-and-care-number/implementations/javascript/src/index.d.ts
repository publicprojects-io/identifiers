/**
 * # Health and Care (H&C) Number — Tuaisceart Eireann
 *
 * Validate the Health and Care (H&C) Number of Tuaisceart Eireann (Health and Care (H&C) Number).
 *
 * Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come
 * from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across
 * Health and Social Care Tuaisceart Eireann (HSCNI).
 *
 * **Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and
 * prescriptions across Tuaisceart Eireann.
 *
 * | | |
 * |---|---|
 * | Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
 * | Identifier | Health and Care (H&C) Number |
 * | Native name | Health and Care (H&C) Number |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.
 *
 * ## Validation rules
 *
 * Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A
 * remainder that would give check digit 10 is never issued, so it is invalid.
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
 * ```js
 * import { validate, TuaisceartEireannHealthAndCareNumber } from "@publicprojects/tuaisceart-eireann-health-and-care-number-with-javascript";
 *
 * validate("943 476 5919"); // { valid: true }
 * TuaisceartEireannHealthAndCareNumber.parse("943 476 5919").value; // "9434765919"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `tuaisceart-eireann-health-and-care-number`: same rules, same error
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
 * Thrown by {@link TuaisceartEireannHealthAndCareNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Health and Care (H&C) Number (Tuaisceart Eireann): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("943 476 5919"); // { valid: true }
 * validate("§43 476 5919"); // { valid: false, error: "Characters" }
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
 * compact("943 476 5919"); // "9434765919"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Health and Care (H&C) Number (Tuaisceart Eireann) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link TuaisceartEireannHealthAndCareNumber.parse} or {@link TuaisceartEireannHealthAndCareNumber.tryParse}.
 */
export declare class TuaisceartEireannHealthAndCareNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): TuaisceartEireannHealthAndCareNumber;
    /**
     * Like {@link TuaisceartEireannHealthAndCareNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): TuaisceartEireannHealthAndCareNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
