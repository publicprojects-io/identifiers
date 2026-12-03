/**
 * # South African Identity Number — South Africa
 *
 * Validate the South African Identity Number of South Africa (South African Identity Number).
 *
 * Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four
 * encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0
 * citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern
 * cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.
 *
 * **Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and
 * required to register for both public (NHI-track) and private medical aid schemes.
 *
 * | | |
 * |---|---|
 * | Country | South Africa (South Africa), ISO 3166 code `ZA` |
 * | Identifier | South African Identity Number |
 * | Native name | South African Identity Number |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four
 * encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0
 * citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern
 * cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.
 *
 * ## Validation rules
 *
 * Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit,
 * and a Luhn check digit.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, SouthAfricaIdentityNumber } from "@publicprojects/south-africa-identity-number-with-javascript";
 *
 * validate("8001015009087"); // { valid: true }
 * SouthAfricaIdentityNumber.parse("8001015009087").value; // "8001015009087"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `south-africa-identity-number`: same rules,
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
 * Thrown by {@link SouthAfricaIdentityNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a South African Identity Number (South Africa): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("8001015009087"); // { valid: true }
 * validate("§001015009087"); // { valid: false, error: "Characters" }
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
 * compact("8001015009087"); // "8001015009087"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A South African Identity Number (South Africa) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SouthAfricaIdentityNumber.parse} or {@link SouthAfricaIdentityNumber.tryParse}.
 */
export declare class SouthAfricaIdentityNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SouthAfricaIdentityNumber;
    /**
     * Like {@link SouthAfricaIdentityNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SouthAfricaIdentityNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
