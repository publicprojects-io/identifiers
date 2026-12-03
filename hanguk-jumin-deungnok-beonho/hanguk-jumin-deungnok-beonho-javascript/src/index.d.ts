/**
 * # Resident Registration Number (RRN) — South Korea
 *
 * Validate the Resident Registration Number (RRN) of South Korea (주민등록번호 (Jumin Deungnok Beonho)).
 *
 * Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
 * the seventh digit encodes sex and birth century; digits eight through eleven encode place of
 * registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
 * the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this
 * number.
 *
 * **Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for
 * enrolling in National Health Insurance, banking, and most administrative services.
 *
 * | | |
 * |---|---|
 * | Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
 * | Identifier | Resident Registration Number (RRN) |
 * | Native name | 주민등록번호 (Jumin Deungnok Beonho) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD);
 * the seventh digit encodes sex and birth century; digits eight through eleven encode place of
 * registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over
 * the preceding twelve.
 *
 * ## Validation rules
 *
 * Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
 * 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
 * digit, so the old check is not applied: only the date.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, HangukJuminDeungnokBeonho } from "@publicprojects/hanguk-jumin-deungnok-beonho-with-javascript";
 *
 * validate("800101-1234567"); // { valid: true }
 * HangukJuminDeungnokBeonho.parse("800101-1234567").value; // "8001011234567"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `hanguk-jumin-deungnok-beonho`: same rules,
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
 * Thrown by {@link HangukJuminDeungnokBeonho.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Resident Registration Number (RRN) (South Korea): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("800101-1234567"); // { valid: true }
 * validate("§00101-1234567"); // { valid: false, error: "Characters" }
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
 * compact("800101-1234567"); // "8001011234567"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Resident Registration Number (RRN) (South Korea) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link HangukJuminDeungnokBeonho.parse} or {@link HangukJuminDeungnokBeonho.tryParse}.
 */
export declare class HangukJuminDeungnokBeonho {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): HangukJuminDeungnokBeonho;
    /**
     * Like {@link HangukJuminDeungnokBeonho.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): HangukJuminDeungnokBeonho | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
