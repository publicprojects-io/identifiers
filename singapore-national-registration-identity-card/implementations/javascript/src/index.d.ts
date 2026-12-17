/**
 * # National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) — Singapore
 *
 * Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number
 * (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification
 * Number (FIN)).
 *
 * One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
 * foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
 * letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
 * products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
 * (10 - remainder) through a lookup table to a letter.
 *
 * **Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series
 * NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life
 * national health schemes.
 *
 * | | |
 * |---|---|
 * | Country | Singapore (Singapore), ISO 3166 code `SG` |
 * | Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M
 * for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by
 * multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for
 * a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder)
 * through a lookup table to a letter.
 *
 * ## Validation rules
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
 * import { validate, SingaporeNationalRegistrationIdentityCard } from "@publicprojects/singapore-national-registration-identity-card-with-javascript";
 *
 * validate("S1234567D"); // { valid: true }
 * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value; // "S1234567D"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `singapore-national-registration-identity-card`: same rules, same error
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
 * Thrown by {@link SingaporeNationalRegistrationIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("S1234567D"); // { valid: true }
 * validate("§1234567D"); // { valid: false, error: "Characters" }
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
 * compact("S1234567D"); // "S1234567D"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SingaporeNationalRegistrationIdentityCard.parse} or {@link SingaporeNationalRegistrationIdentityCard.tryParse}.
 */
export declare class SingaporeNationalRegistrationIdentityCard {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SingaporeNationalRegistrationIdentityCard;
    /**
     * Like {@link SingaporeNationalRegistrationIdentityCard.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SingaporeNationalRegistrationIdentityCard | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
