/**
 * # Personal Identity Number — Sweden
 *
 * Validate the Personal Identity Number of Sweden (Personnummer).
 *
 * National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
 * automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
 * is the individual serial number whose third digit is odd for males and even for females, and Q is
 * a Luhn check digit.
 *
 * **Where to find it:** Passports, national ID cards, driving licences, health-care cards,
 * payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).
 *
 * | | |
 * |---|---|
 * | Country | Sweden (Sverige), ISO 3166 code `SE` |
 * | Identifier | Personal Identity Number |
 * | Native name | Personnummer |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even
 * female), and Q a Luhn check digit.
 *
 * ## Validation rules
 *
 * Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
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
 * import { validate, SverigePersonnummer } from "@publicprojects/sverige-personnummer-with-javascript";
 *
 * validate("811218-9876"); // { valid: true }
 * SverigePersonnummer.parse("811218-9876").value; // "8112189876"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `sverige-personnummer`: same rules, same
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
 * Thrown by {@link SverigePersonnummer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Personal Identity Number (Sweden): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("811218-9876"); // { valid: true }
 * validate("§11218-9876"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (also removes "+"); nothing else is
 * touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("811218-9876"); // "8112189876"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Personal Identity Number (Sweden) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SverigePersonnummer.parse} or {@link SverigePersonnummer.tryParse}.
 */
export declare class SverigePersonnummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SverigePersonnummer;
    /**
     * Like {@link SverigePersonnummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SverigePersonnummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
