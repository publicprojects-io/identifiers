/**
 * # Population Identification Number (NIK) — Indonesia
 *
 * Validate the Population Identification Number (NIK) of Indonesia (Nomor Induk Kependudukan
 * (NIK)).
 *
 * Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * **Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to
 * enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.
 *
 * | | |
 * |---|---|
 * | Country | Indonesia (Indonesia), ISO 3166 code `ID` |
 * | Identifier | Population Identification Number (NIK) |
 * | Native name | Nomor Induk Kependudukan (NIK) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * ## Validation rules
 *
 * Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a
 * woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, IndonesiaNomorIndukKependudukan } from "@publicprojects/indonesia-nomor-induk-kependudukan-with-javascript";
 *
 * validate("3171 0145 0180 0001"); // { valid: true }
 * IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001").value; // "3171014501800001"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `indonesia-nomor-induk-kependudukan`: same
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
 * Thrown by {@link IndonesiaNomorIndukKependudukan.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Population Identification Number (NIK) (Indonesia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("3171 0145 0180 0001"); // { valid: true }
 * validate("§171 0145 0180 0001"); // { valid: false, error: "Characters" }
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
 * compact("3171 0145 0180 0001"); // "3171014501800001"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Population Identification Number (NIK) (Indonesia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link IndonesiaNomorIndukKependudukan.parse} or {@link IndonesiaNomorIndukKependudukan.tryParse}.
 */
export declare class IndonesiaNomorIndukKependudukan {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): IndonesiaNomorIndukKependudukan;
    /**
     * Like {@link IndonesiaNomorIndukKependudukan.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): IndonesiaNomorIndukKependudukan | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
