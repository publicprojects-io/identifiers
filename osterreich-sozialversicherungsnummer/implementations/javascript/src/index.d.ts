/**
 * # Social Insurance Number (SVNR) — Austria
 *
 * Validate the Social Insurance Number (SVNR) of Austria (Sozialversicherungsnummer (SVNR)).
 *
 * Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not
 * zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode
 * date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by
 * one and the check digit recalculated.
 *
 * **Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and
 * required for every statutory health-insurance (Sozialversicherung), pension, and employment
 * record.
 *
 * | | |
 * |---|---|
 * | Country | Austria (Österreich), ISO 3166 code `AT` |
 * | Identifier | Social Insurance Number (SVNR) |
 * | Native name | Sozialversicherungsnummer (SVNR) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not
 * zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode
 * date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by
 * one and the check digit recalculated.
 *
 * ## Validation rules
 *
 * Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth
 * DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a
 * remainder of 10 is never issued.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, OsterreichSozialversicherungsnummer } from "@publicprojects/osterreich-sozialversicherungsnummer-with-javascript";
 *
 * validate("1237 010180"); // { valid: true }
 * OsterreichSozialversicherungsnummer.parse("1237 010180").value; // "1237010180"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `osterreich-sozialversicherungsnummer`:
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
 * Thrown by {@link OsterreichSozialversicherungsnummer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Social Insurance Number (SVNR) (Austria): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1237 010180"); // { valid: true }
 * validate("§237 010180"); // { valid: false, error: "Characters" }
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
 * compact("1237 010180"); // "1237010180"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Social Insurance Number (SVNR) (Austria) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link OsterreichSozialversicherungsnummer.parse} or {@link OsterreichSozialversicherungsnummer.tryParse}.
 */
export declare class OsterreichSozialversicherungsnummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): OsterreichSozialversicherungsnummer;
    /**
     * Like {@link OsterreichSozialversicherungsnummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): OsterreichSozialversicherungsnummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
