/**
 * # Citizen Identification Number (CCCD) — Viet Nam
 *
 * Validate the Citizen Identification Number (CCCD) of Viet Nam (Số căn cước công dân (CCCD)).
 *
 * Twelve digits: a three-digit code for the province or country of registration, one digit for
 * gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the
 * 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits.
 * There is no published check digit.
 *
 * **Where to find it:** Printed on the Citizen Identity Card (Căn cước công dân), and used for
 * health insurance, banking, tax and government services.
 *
 * | | |
 * |---|---|
 * | Country | Viet Nam (Việt Nam), ISO 3166 code `VN` |
 * | Identifier | Citizen Identification Number (CCCD) |
 * | Native name | Số căn cước công dân (CCCD) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Twelve digits: a three-digit code for the province or country of registration, one digit for
 * gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the
 * 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits.
 * There is no published check digit.
 *
 * ## Validation rules
 *
 * Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two
 * digits of the year of birth, and six random digits. No check digit is published.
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
 * import { validate, VietNamCanCuocCongDan } from "@publicprojects/viet-nam-can-cuoc-cong-dan-with-javascript";
 *
 * validate("001 0 80 123456"); // { valid: true }
 * VietNamCanCuocCongDan.parse("001 0 80 123456").value; // "001080123456"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `viet-nam-can-cuoc-cong-dan`: same rules,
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
 * Thrown by {@link VietNamCanCuocCongDan.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Citizen Identification Number (CCCD) (Viet Nam): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("001 0 80 123456"); // { valid: true }
 * validate("§01 0 80 123456"); // { valid: false, error: "Characters" }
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
 * compact("001 0 80 123456"); // "001080123456"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Citizen Identification Number (CCCD) (Viet Nam) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link VietNamCanCuocCongDan.parse} or {@link VietNamCanCuocCongDan.tryParse}.
 */
export declare class VietNamCanCuocCongDan {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): VietNamCanCuocCongDan;
    /**
     * Like {@link VietNamCanCuocCongDan.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): VietNamCanCuocCongDan | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
