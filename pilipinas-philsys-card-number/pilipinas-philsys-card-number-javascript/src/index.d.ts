/**
 * # PhilSys Card Number (PCN) — Philippines
 *
 * Validate the PhilSys Card Number (PCN) of Philippines (PhilSys Card Number (PCN)).
 *
 * Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the
 * public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no
 * check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the
 * PCN.
 *
 * **Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its
 * signed QR code.
 *
 * | | |
 * |---|---|
 * | Country | Philippines (Pilipinas), ISO 3166 code `PH` |
 * | Identifier | PhilSys Card Number (PCN) |
 * | Native name | PhilSys Card Number (PCN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the
 * public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no
 * check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the
 * PCN.
 *
 * ## Validation rules
 *
 * Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front
 * of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes
 * nothing about the holder and no check digit is published. Do not collect the PSN.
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
 * import { validate, PilipinasPhilsysCardNumber } from "@publicprojects/pilipinas-philsys-card-number-with-javascript";
 *
 * validate("1234-5678-9012-3456"); // { valid: true }
 * PilipinasPhilsysCardNumber.parse("1234-5678-9012-3456").value; // "1234567890123456"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `pilipinas-philsys-card-number`: same
 * rules, same error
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
 * Thrown by {@link PilipinasPhilsysCardNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a PhilSys Card Number (PCN) (Philippines): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1234-5678-9012-3456"); // { valid: true }
 * validate("§234-5678-9012-3456"); // { valid: false, error: "Characters" }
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
 * compact("1234-5678-9012-3456"); // "1234567890123456"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A PhilSys Card Number (PCN) (Philippines) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PilipinasPhilsysCardNumber.parse} or {@link PilipinasPhilsysCardNumber.tryParse}.
 */
export declare class PilipinasPhilsysCardNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PilipinasPhilsysCardNumber;
    /**
     * Like {@link PilipinasPhilsysCardNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PilipinasPhilsysCardNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
