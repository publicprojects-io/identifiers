/**
 * # Swiss Social Security Number (AHV/AVS Number) — Switzerland
 *
 * Validate the Swiss Social Security Number (AHV/AVS Number) of Switzerland (AHV-Nummer / Numéro
 * AVS).
 *
 * Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008. Used as the key for Switzerland's mandatory universal
 * health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.
 *
 * **Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré /
 * Versichertenkarte), the AHV/AVS card, and payslips.
 *
 * | | |
 * |---|---|
 * | Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
 * | Identifier | Swiss Social Security Number (AHV/AVS Number) |
 * | Native name | AHV-Nummer / Numéro AVS |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008.
 *
 * ## Validation rules
 *
 * Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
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
 * import { validate, SchweizAhvNummer } from "@publicprojects/schweiz-ahv-nummer-with-javascript";
 *
 * validate("756.9217.0769.85"); // { valid: true }
 * SchweizAhvNummer.parse("756.9217.0769.85").value; // "7569217076985"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `schweiz-ahv-nummer`: same rules, same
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
 * Thrown by {@link SchweizAhvNummer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Swiss Social Security Number (AHV/AVS Number) (Switzerland): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("756.9217.0769.85"); // { valid: true }
 * validate("§56.9217.0769.85"); // { valid: false, error: "Characters" }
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
 * compact("756.9217.0769.85"); // "7569217076985"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Swiss Social Security Number (AHV/AVS Number) (Switzerland) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SchweizAhvNummer.parse} or {@link SchweizAhvNummer.tryParse}.
 */
export declare class SchweizAhvNummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SchweizAhvNummer;
    /**
     * Like {@link SchweizAhvNummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SchweizAhvNummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
