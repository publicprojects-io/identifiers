/**
 * # National Identity Card Number — Liechtenstein
 *
 * Validate the National Identity Card Number of Liechtenstein (Identitätskarten-Nummer).
 *
 * Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on
 * each renewal of the identity card.
 *
 * **Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office
 * of Civil Affairs (Amt für Zivilstandswesen).
 *
 * | | |
 * |---|---|
 * | Country | Liechtenstein (Liechtenstein), ISO 3166 code `LI` |
 * | Identifier | National Identity Card Number |
 * | Native name | Identitätskarten-Nummer |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.
 *
 * ## Validation rules
 *
 * Two upper-case letters followed by digits: eight by the published format, nine in the published
 * example (ID022143586), so both are accepted. No check digit is published.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, LiechtensteinNationalIdentityCardNumber } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";
 *
 * validate("ID022143586"); // { valid: true }
 * LiechtensteinNationalIdentityCardNumber.parse("ID022143586").value; // "ID022143586"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `liechtenstein-national-identity-card-number`: same rules, same error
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
 * Thrown by {@link LiechtensteinNationalIdentityCardNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Identity Card Number (Liechtenstein): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("ID022143586"); // { valid: true }
 * validate("§D022143586"); // { valid: false, error: "Characters" }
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
 * compact("ID022143586"); // "ID022143586"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Identity Card Number (Liechtenstein) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link LiechtensteinNationalIdentityCardNumber.parse} or {@link LiechtensteinNationalIdentityCardNumber.tryParse}.
 */
export declare class LiechtensteinNationalIdentityCardNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): LiechtensteinNationalIdentityCardNumber;
    /**
     * Like {@link LiechtensteinNationalIdentityCardNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): LiechtensteinNationalIdentityCardNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
