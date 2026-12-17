/**
 * # Permanent Account Number (PAN) — India
 *
 * Validate the Permanent Account Number (PAN) of India (Permanent Account Number (PAN)).
 *
 * Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
 * for the holder's status (P for an individual), the first letter of the surname or name, a
 * four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
 *
 * **Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS
 * certificates, bank account opening forms and invoices.
 *
 * | | |
 * |---|---|
 * | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
 * | Identifier | Permanent Account Number (PAN) |
 * | Native name | Permanent Account Number (PAN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
 * for the holder's status (P for an individual), the first letter of the surname or name, a
 * four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
 *
 * ## Validation rules
 *
 * Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
 * individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
 * body of individuals, L local authority, J artificial juridical person, G government), the first
 * letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
 * not published.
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
 * import { validate, BharatPermanentAccountNumber } from "@publicprojects/bharat-permanent-account-number-with-javascript";
 *
 * validate("ABCPE1234F"); // { valid: true }
 * BharatPermanentAccountNumber.parse("ABCPE1234F").value; // "ABCPE1234F"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `bharat-permanent-account-number`: same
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
 * Thrown by {@link BharatPermanentAccountNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Permanent Account Number (PAN) (India): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("ABCPE1234F"); // { valid: true }
 * validate("§BCPE1234F"); // { valid: false, error: "Characters" }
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
 * compact("ABCPE1234F"); // "ABCPE1234F"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Permanent Account Number (PAN) (India) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link BharatPermanentAccountNumber.parse} or {@link BharatPermanentAccountNumber.tryParse}.
 */
export declare class BharatPermanentAccountNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): BharatPermanentAccountNumber;
    /**
     * Like {@link BharatPermanentAccountNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): BharatPermanentAccountNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
