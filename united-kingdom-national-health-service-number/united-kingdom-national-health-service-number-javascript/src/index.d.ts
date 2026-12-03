/**
 * # National Health Service (NHS) Number — United Kingdom
 *
 * Validate the National Health Service (NHS) Number of United Kingdom (National Health Service
 * (NHS) Number).
 *
 * Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4
 * format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes
 * (CHI and H&C Number) using the same ten-digit shape.
 *
 * **Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and
 * the NHS App.
 *
 * | | |
 * |---|---|
 * | Country | United Kingdom (United Kingdom), ISO 3166 code `GB` |
 * | Identifier | National Health Service (NHS) Number |
 * | Native name | National Health Service (NHS) Number |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the
 * Isle of Man.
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
 * import { validate, UnitedKingdomNationalHealthServiceNumber } from "@publicprojects/united-kingdom-national-health-service-number-with-javascript";
 *
 * validate("943 476 5919"); // { valid: true }
 * UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919").value; // "9434765919"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `united-kingdom-national-health-service-number`: same rules, same error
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
 * Thrown by {@link UnitedKingdomNationalHealthServiceNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Health Service (NHS) Number (United Kingdom): `{ valid: true }`, or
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
 * A National Health Service (NHS) Number (United Kingdom) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link UnitedKingdomNationalHealthServiceNumber.parse} or {@link UnitedKingdomNationalHealthServiceNumber.tryParse}.
 */
export declare class UnitedKingdomNationalHealthServiceNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): UnitedKingdomNationalHealthServiceNumber;
    /**
     * Like {@link UnitedKingdomNationalHealthServiceNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): UnitedKingdomNationalHealthServiceNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
