/**
 * # PhilHealth Identification Number (PIN) — Philippines
 *
 * Validate the PhilHealth Identification Number (PIN) of Philippines (PhilHealth Identification
 * Number (PIN)).
 *
 * Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every
 * enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit
 * algorithm; correctness is confirmed against PhilHealth's own membership records.
 *
 * **Where to find it:** Printed on the PhilHealth Member Data Record (MDR) and ID card, and shown
 * in the PhilHealth mobile app and online member portal.
 *
 * | | |
 * |---|---|
 * | Country | Philippines (Pilipinas), ISO 3166 code `PH` |
 * | Identifier | PhilHealth Identification Number (PIN) |
 * | Native name | PhilHealth Identification Number (PIN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every
 * enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit
 * algorithm; correctness is confirmed against PhilHealth's own membership records.
 *
 * ## Validation rules
 *
 * Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against
 * its membership records.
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
 * import { validate, PilipinasPhilhealthIdentificationNumber } from "@publicprojects/pilipinas-philhealth-identification-number-with-javascript";
 *
 * validate("12-345678901-2"); // { valid: true }
 * PilipinasPhilhealthIdentificationNumber.parse("12-345678901-2").value; // "123456789012"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `pilipinas-philhealth-identification-number`: same rules, same error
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
 * Thrown by {@link PilipinasPhilhealthIdentificationNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a PhilHealth Identification Number (PIN) (Philippines): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("12-345678901-2"); // { valid: true }
 * validate("§2-345678901-2"); // { valid: false, error: "Characters" }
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
 * compact("12-345678901-2"); // "123456789012"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A PhilHealth Identification Number (PIN) (Philippines) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PilipinasPhilhealthIdentificationNumber.parse} or {@link PilipinasPhilhealthIdentificationNumber.tryParse}.
 */
export declare class PilipinasPhilhealthIdentificationNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PilipinasPhilhealthIdentificationNumber;
    /**
     * Like {@link PilipinasPhilhealthIdentificationNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PilipinasPhilhealthIdentificationNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
