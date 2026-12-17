/**
 * # Civil ID Number — Kuwait
 *
 * Validate the Civil ID Number of Kuwait (الرقم المدني (al-Raqm al-Madanī)).
 *
 * Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for
 * the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11
 * check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the
 * ones community validators agree on. The same number is the individual tax identification number.
 *
 * **Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown
 * in the Kuwait Mobile ID and Sahel apps.
 *
 * | | |
 * |---|---|
 * | Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
 * | Identifier | Civil ID Number |
 * | Native name | الرقم المدني (al-Raqm al-Madanī) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for
 * the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11
 * check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the
 * ones community validators agree on. The same number is the individual tax identification number.
 *
 * ## Validation rules
 *
 * Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a
 * four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2,
 * summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority
 * for Civil Information does not publish the weights; they are the ones community validators agree
 * on, so a checksum failure deserves a second look.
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
 * import { validate, AlKuwaytAlRaqmAlMadani } from "@publicprojects/al-kuwayt-al-raqm-al-madani-with-javascript";
 *
 * validate("290011501239"); // { valid: true }
 * AlKuwaytAlRaqmAlMadani.parse("290011501239").value; // "290011501239"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `al-kuwayt-al-raqm-al-madani`: same rules,
 * same error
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
 * Thrown by {@link AlKuwaytAlRaqmAlMadani.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Civil ID Number (Kuwait): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("290011501239"); // { valid: true }
 * validate("§90011501239"); // { valid: false, error: "Characters" }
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
 * compact("290011501239"); // "290011501239"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Civil ID Number (Kuwait) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link AlKuwaytAlRaqmAlMadani.parse} or {@link AlKuwaytAlRaqmAlMadani.tryParse}.
 */
export declare class AlKuwaytAlRaqmAlMadani {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): AlKuwaytAlRaqmAlMadani;
    /**
     * Like {@link AlKuwaytAlRaqmAlMadani.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): AlKuwaytAlRaqmAlMadani | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
