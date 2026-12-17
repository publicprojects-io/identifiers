/**
 * # Computerized National Identity Card Number (CNIC) — Pakistan
 *
 * Validate the Computerized National Identity Card Number (CNIC) of Pakistan (قومی شناختی کارڈ نمبر
 * (Qaumī Shanākhtī Card Number)).
 *
 * Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division,
 * district and tehsil), a seven-digit family number, and a final digit that is odd for a male and
 * even for a female. There is no check digit.
 *
 * **Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA,
 * and asked for by hospitals, banks, schools and government services.
 *
 * | | |
 * |---|---|
 * | Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
 * | Identifier | Computerized National Identity Card Number (CNIC) |
 * | Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division,
 * district and tehsil), a seven-digit family number, and a final digit that is odd for a male and
 * even for a female. There is no check digit.
 *
 * ## Validation rules
 *
 * Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a
 * seven-digit family number, and a final digit that is odd for a male and even for a female. There
 * is no check digit.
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
 * import { validate, PakistanComputerizedNationalIdentityCard } from "@publicprojects/pakistan-computerized-national-identity-card-with-javascript";
 *
 * validate("35202-1234567-1"); // { valid: true }
 * PakistanComputerizedNationalIdentityCard.parse("35202-1234567-1").value; // "3520212345671"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `pakistan-computerized-national-identity-card`: same rules, same error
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
 * Thrown by {@link PakistanComputerizedNationalIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Computerized National Identity Card Number (CNIC) (Pakistan): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("35202-1234567-1"); // { valid: true }
 * validate("§5202-1234567-1"); // { valid: false, error: "Characters" }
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
 * compact("35202-1234567-1"); // "3520212345671"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Computerized National Identity Card Number (CNIC) (Pakistan) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PakistanComputerizedNationalIdentityCard.parse} or {@link PakistanComputerizedNationalIdentityCard.tryParse}.
 */
export declare class PakistanComputerizedNationalIdentityCard {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PakistanComputerizedNationalIdentityCard;
    /**
     * Like {@link PakistanComputerizedNationalIdentityCard.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PakistanComputerizedNationalIdentityCard | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
