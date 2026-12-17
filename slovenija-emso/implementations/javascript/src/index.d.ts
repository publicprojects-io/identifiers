/**
 * # Unique Master Citizen Number (EMŠO) — Slovenia
 *
 * Validate the Unique Master Citizen Number (EMŠO) of Slovenia (Enotna Matična Številka Občana
 * (EMŠO)).
 *
 * Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the
 * year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19
 * Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89
 * Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex
 * and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined
 * in Article 4 of the Regulation on the way of assigning the personal identification number.
 *
 * **Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth
 * certificate, and tax records.
 *
 * | | |
 * |---|---|
 * | Country | Slovenia (Slovenija), ISO 3166 code `SI` |
 * | Identifier | Unique Master Citizen Number (EMŠO) |
 * | Native name | Enotna Matična Številka Občana (EMŠO) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a
 * sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.
 *
 * ## Validation rules
 *
 * Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a
 * two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus
 * the remainder; 11 gives 0, and 10 is never issued).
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
 * import { validate, SlovenijaEmso } from "@publicprojects/slovenija-emso-with-javascript";
 *
 * validate("0101006500006"); // { valid: true }
 * SlovenijaEmso.parse("0101006500006").value; // "0101006500006"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `slovenija-emso`: same rules, same error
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
 * Thrown by {@link SlovenijaEmso.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Unique Master Citizen Number (EMŠO) (Slovenia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("0101006500006"); // { valid: true }
 * validate("§101006500006"); // { valid: false, error: "Characters" }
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
 * compact("0101006500006"); // "0101006500006"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Unique Master Citizen Number (EMŠO) (Slovenia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SlovenijaEmso.parse} or {@link SlovenijaEmso.tryParse}.
 */
export declare class SlovenijaEmso {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SlovenijaEmso;
    /**
     * Like {@link SlovenijaEmso.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SlovenijaEmso | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
