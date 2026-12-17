/**
 * # Hong Kong Identity Card Number — Hong Kong
 *
 * Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).
 *
 * One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * **Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals,
 * clinics, banks, employers and government services.
 *
 * | | |
 * |---|---|
 * | Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
 * | Identifier | Hong Kong Identity Card Number |
 * | Native name | 香港身份證號碼 |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * ## Validation rules
 *
 * One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, HongKongIdentityCard } from "@publicprojects/hong-kong-identity-card-with-javascript";
 *
 * validate("A123456(3)"); // { valid: true }
 * HongKongIdentityCard.parse("A123456(3)").value; // "A1234563"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `hong-kong-identity-card`: same rules, same
 * error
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
 * Thrown by {@link HongKongIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Hong Kong Identity Card Number (Hong Kong): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("A123456(3)"); // { valid: true }
 * validate("§123456(3)"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (also removes the brackets around
 * the check digit); nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("A123456(3)"); // "A1234563"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Hong Kong Identity Card Number (Hong Kong) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link HongKongIdentityCard.parse} or {@link HongKongIdentityCard.tryParse}.
 */
export declare class HongKongIdentityCard {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): HongKongIdentityCard;
    /**
     * Like {@link HongKongIdentityCard.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): HongKongIdentityCard | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
