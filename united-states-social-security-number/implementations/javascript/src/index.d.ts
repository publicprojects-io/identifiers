/**
 * # Social Security Number (SSN) — United States
 *
 * Validate the Social Security Number (SSN) of United States (Social Security Number (SSN)).
 *
 * Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936
 * to track workers' earnings; randomised since 2011. Now a de facto national identifier in the
 * United States.
 *
 * **Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and
 * the SSA "my Social Security" portal.
 *
 * | | |
 * |---|---|
 * | Country | United States (United States), ISO 3166 code `US` |
 * | Identifier | Social Security Number (SSN) |
 * | Native name | Social Security Number (SSN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check
 * digit.
 *
 * ## Validation rules
 *
 * Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area
 * of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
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
 * import { validate, UnitedStatesSocialSecurityNumber } from "@publicprojects/united-states-social-security-number-with-javascript";
 *
 * validate("123-45-6789"); // { valid: true }
 * UnitedStatesSocialSecurityNumber.parse("123-45-6789").value; // "123456789"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `united-states-social-security-number`:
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
 * Thrown by {@link UnitedStatesSocialSecurityNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Social Security Number (SSN) (United States): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("123-45-6789"); // { valid: true }
 * validate("§23-45-6789"); // { valid: false, error: "Characters" }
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
 * compact("123-45-6789"); // "123456789"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Social Security Number (SSN) (United States) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link UnitedStatesSocialSecurityNumber.parse} or {@link UnitedStatesSocialSecurityNumber.tryParse}.
 */
export declare class UnitedStatesSocialSecurityNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): UnitedStatesSocialSecurityNumber;
    /**
     * Like {@link UnitedStatesSocialSecurityNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): UnitedStatesSocialSecurityNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
