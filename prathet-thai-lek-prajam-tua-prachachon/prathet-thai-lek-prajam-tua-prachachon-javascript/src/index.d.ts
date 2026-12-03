/**
 * # National Identification Number — Thailand
 *
 * Validate the National Identification Number of Thailand (เลขประจำตัวประชาชน (Lek Prajam Tua
 * Prachachon)).
 *
 * Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province
 * office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number;
 * digit 13 is a Modulus-11 check digit computed over the first twelve digits.
 *
 * **Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to
 * register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national
 * health-insurance system.
 *
 * | | |
 * |---|---|
 * | Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
 * | Identifier | National Identification Number |
 * | Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province
 * office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number;
 * digit 13 is a Modulus-11 check digit computed over the first twelve digits.
 *
 * ## Validation rules
 *
 * Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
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
 * import { validate, PrathetThaiLekPrajamTuaPrachachon } from "@publicprojects/prathet-thai-lek-prajam-tua-prachachon-with-javascript";
 *
 * validate("1-1017-00203-51-4"); // { valid: true }
 * PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4").value; // "1101700203514"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `prathet-thai-lek-prajam-tua-prachachon`:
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
 * Thrown by {@link PrathetThaiLekPrajamTuaPrachachon.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Identification Number (Thailand): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1-1017-00203-51-4"); // { valid: true }
 * validate("§-1017-00203-51-4"); // { valid: false, error: "Characters" }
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
 * compact("1-1017-00203-51-4"); // "1101700203514"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Identification Number (Thailand) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PrathetThaiLekPrajamTuaPrachachon.parse} or {@link PrathetThaiLekPrajamTuaPrachachon.tryParse}.
 */
export declare class PrathetThaiLekPrajamTuaPrachachon {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PrathetThaiLekPrajamTuaPrachachon;
    /**
     * Like {@link PrathetThaiLekPrajamTuaPrachachon.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PrathetThaiLekPrajamTuaPrachachon | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
