/**
 * # National Identification Number (Matricule) — Luxembourg
 *
 * Validate the National Identification Number (Matricule) of Luxembourg (Numéro d'Identification
 * Nationale (Matricule)).
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * **Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de
 * la sécurité sociale) health-insurance registration, tax, and social-security records.
 *
 * | | |
 * |---|---|
 * | Country | Luxembourg (Luxembourg), ISO 3166 code `LU` |
 * | Identifier | National Identification Number (Matricule) |
 * | Native name | Numéro d'Identification Nationale (Matricule) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * ## Validation rules
 *
 * Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, LuxembourgMatricule } from "@publicprojects/luxembourg-matricule-with-javascript";
 *
 * validate("1893 1201 05732"); // { valid: true }
 * LuxembourgMatricule.parse("1893 1201 05732").value; // "1893120105732"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `luxembourg-matricule`: same rules, same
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
 * Thrown by {@link LuxembourgMatricule.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Identification Number (Matricule) (Luxembourg): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1893 1201 05732"); // { valid: true }
 * validate("§893 1201 05732"); // { valid: false, error: "Characters" }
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
 * compact("1893 1201 05732"); // "1893120105732"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Identification Number (Matricule) (Luxembourg) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link LuxembourgMatricule.parse} or {@link LuxembourgMatricule.tryParse}.
 */
export declare class LuxembourgMatricule {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): LuxembourgMatricule;
    /**
     * Like {@link LuxembourgMatricule.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): LuxembourgMatricule | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
