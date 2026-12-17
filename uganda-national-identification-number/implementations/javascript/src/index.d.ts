/**
 * # National Identification Number (NIN) — Uganda
 *
 * Validate the National Identification Number (NIN) of Uganda (National Identification Number
 * (NIN)).
 *
 * Fourteen characters issued by the National Identification and Registration Authority (NIRA): two
 * letters (such as CM or CF, citizen male or female), eight digits beginning with the last two
 * digits of the year of birth, and four letters or digits. No check algorithm is published.
 *
 * **Where to find it:** Printed on the Ugandan national identity card, and asked for to register a
 * SIM card, open a bank account or access public services.
 *
 * | | |
 * |---|---|
 * | Country | Uganda (Uganda), ISO 3166 code `UG` |
 * | Identifier | National Identification Number (NIN) |
 * | Native name | National Identification Number (NIN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen characters issued by the National Identification and Registration Authority (NIRA): two
 * letters (such as CM or CF, citizen male or female), eight digits beginning with the last two
 * digits of the year of birth, and four letters or digits. No check algorithm is published.
 *
 * ## Validation rules
 *
 * Fourteen characters issued by the National Identification and Registration Authority: two letters
 * (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of
 * the year of birth, and four letters or digits. No check algorithm is published.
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
 * import { validate, UgandaNationalIdentificationNumber } from "@publicprojects/uganda-national-identification-number-with-javascript";
 *
 * validate("CM90123456ABCD"); // { valid: true }
 * UgandaNationalIdentificationNumber.parse("CM90123456ABCD").value; // "CM90123456ABCD"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `uganda-national-identification-number`:
 * same rules, same error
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
 * Thrown by {@link UgandaNationalIdentificationNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Identification Number (NIN) (Uganda): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("CM90123456ABCD"); // { valid: true }
 * validate("§M90123456ABCD"); // { valid: false, error: "Characters" }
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
 * compact("CM90123456ABCD"); // "CM90123456ABCD"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Identification Number (NIN) (Uganda) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link UgandaNationalIdentificationNumber.parse} or {@link UgandaNationalIdentificationNumber.tryParse}.
 */
export declare class UgandaNationalIdentificationNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): UgandaNationalIdentificationNumber;
    /**
     * Like {@link UgandaNationalIdentificationNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): UgandaNationalIdentificationNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
