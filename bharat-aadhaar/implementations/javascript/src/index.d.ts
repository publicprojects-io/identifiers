/**
 * # Aadhaar — India
 *
 * Validate the Aadhaar of India (आधार (Aadhaar)).
 *
 * Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed
 * with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every
 * single-digit error and every adjacent-digit transposition. Issued by the Unique Identification
 * Authority of India (UIDAI); increasingly required to enrol in government health schemes such as
 * Ayushman Bharat.
 *
 * **Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through
 * the mAadhaar app and UIDAI's online portal.
 *
 * | | |
 * |---|---|
 * | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
 * | Identifier | Aadhaar |
 * | Native name | आधार (Aadhaar) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed
 * with the Verhoeff algorithm, a checksum that detects every single-digit error and every
 * adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).
 *
 * ## Validation rules
 *
 * Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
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
 * import { validate, BharatAadhaar } from "@publicprojects/bharat-aadhaar-with-javascript";
 *
 * validate("2341 2341 2346"); // { valid: true }
 * BharatAadhaar.parse("2341 2341 2346").value; // "234123412346"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `bharat-aadhaar`: same rules, same error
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
 * Thrown by {@link BharatAadhaar.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Aadhaar (India): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("2341 2341 2346"); // { valid: true }
 * validate("§341 2341 2346"); // { valid: false, error: "Characters" }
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
 * compact("2341 2341 2346"); // "234123412346"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Aadhaar (India) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link BharatAadhaar.parse} or {@link BharatAadhaar.tryParse}.
 */
export declare class BharatAadhaar {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): BharatAadhaar;
    /**
     * Like {@link BharatAadhaar.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): BharatAadhaar | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
