/**
 * # Community Health Index (CHI) Number — Scotland
 *
 * Validate the Community Health Index (CHI) Number of Scotland (Community Health Index (CHI)
 * Number).
 *
 * Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of
 * birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check
 * digit.
 *
 * **Where to find it:** Printed on the NHS Scotland medical card, prescriptions, GP correspondence,
 * hospital appointment letters, and the NHS Inform patient portal.
 *
 * | | |
 * |---|---|
 * | Country | Scotland (Alba), ISO 3166 code `GB-SCT` |
 * | Identifier | Community Health Index (CHI) Number |
 * | Native name | Community Health Index (CHI) Number |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even
 * female) + a Modulus-11 check digit.
 *
 * ## Validation rules
 *
 * Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always
 * allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights
 * 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, AlbaCommunityHealthIndex } from "@publicprojects/alba-community-health-index-with-javascript";
 *
 * validate("010180 1238"); // { valid: true }
 * AlbaCommunityHealthIndex.parse("010180 1238").value; // "0101801238"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `alba-community-health-index`: same rules,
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
 * Thrown by {@link AlbaCommunityHealthIndex.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Community Health Index (CHI) Number (Scotland): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("010180 1238"); // { valid: true }
 * validate("§10180 1238"); // { valid: false, error: "Characters" }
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
 * compact("010180 1238"); // "0101801238"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Community Health Index (CHI) Number (Scotland) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link AlbaCommunityHealthIndex.parse} or {@link AlbaCommunityHealthIndex.tryParse}.
 */
export declare class AlbaCommunityHealthIndex {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): AlbaCommunityHealthIndex;
    /**
     * Like {@link AlbaCommunityHealthIndex.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): AlbaCommunityHealthIndex | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
