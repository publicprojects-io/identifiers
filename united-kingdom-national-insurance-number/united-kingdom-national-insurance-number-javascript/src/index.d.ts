/**
 * # National Insurance Number (NINO) — United Kingdom
 *
 * Validate the National Insurance Number (NINO) of United Kingdom (National Insurance Number
 * (NINO)).
 *
 * Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
 * The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O
 * is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO,
 * CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
 *
 * **Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP,
 * payslips, form P60, tax returns, and the HMRC personal tax account.
 *
 * | | |
 * |---|---|
 * | Country | United Kingdom (United Kingdom), ISO 3166 code `GB` |
 * | Identifier | National Insurance Number (NINO) |
 * | Native name | National Insurance Number (NINO) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters
 * D, F, I, Q, U, V and the prefix-2 letter O are excluded.
 *
 * ## Validation rules
 *
 * Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
 * import { validate, UnitedKingdomNationalInsuranceNumber } from "@publicprojects/united-kingdom-national-insurance-number-with-javascript";
 *
 * validate("AB 12 34 56 C"); // { valid: true }
 * UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C").value; // "AB123456C"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `united-kingdom-national-insurance-number`:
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
 * Thrown by {@link UnitedKingdomNationalInsuranceNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Insurance Number (NINO) (United Kingdom): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("AB 12 34 56 C"); // { valid: true }
 * validate("§B 12 34 56 C"); // { valid: false, error: "Characters" }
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
 * compact("AB 12 34 56 C"); // "AB123456C"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Insurance Number (NINO) (United Kingdom) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link UnitedKingdomNationalInsuranceNumber.parse} or {@link UnitedKingdomNationalInsuranceNumber.tryParse}.
 */
export declare class UnitedKingdomNationalInsuranceNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): UnitedKingdomNationalInsuranceNumber;
    /**
     * Like {@link UnitedKingdomNationalInsuranceNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): UnitedKingdomNationalInsuranceNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
