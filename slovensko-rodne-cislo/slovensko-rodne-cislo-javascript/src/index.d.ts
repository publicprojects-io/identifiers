/**
 * # Birth Number / Personal Number — Slovakia
 *
 * Validate the Birth Number / Personal Number of Slovakia (Rodné číslo (RČ)).
 *
 * Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month
 * offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number
 * distinguishing persons born on the same date, and X is a check digit such that the entire number
 * is divisible by 11.
 *
 * **Where to find it:** Birth certificate (rodný list), national ID card (občiansky preukaz),
 * driving licence, and other personal documents.
 *
 * | | |
 * |---|---|
 * | Country | Slovakia (Slovensko), ISO 3166 code `SK` |
 * | Identifier | Birth Number / Personal Number |
 * | Native name | Rodné číslo (RČ) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check
 * digit and the whole number is divisible by 11.
 *
 * ## Validation rules
 *
 * YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
 * divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
 * The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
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
 * import { validate, SlovenskoRodneCislo } from "@publicprojects/slovensko-rodne-cislo-with-javascript";
 *
 * validate("736028/5163"); // { valid: true }
 * SlovenskoRodneCislo.parse("736028/5163").value; // "7360285163"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `slovensko-rodne-cislo`: same rules, same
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
 * Thrown by {@link SlovenskoRodneCislo.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Birth Number / Personal Number (Slovakia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("736028/5163"); // { valid: true }
 * validate("§36028/5163"); // { valid: false, error: "Characters" }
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
 * compact("736028/5163"); // "7360285163"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Birth Number / Personal Number (Slovakia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SlovenskoRodneCislo.parse} or {@link SlovenskoRodneCislo.tryParse}.
 */
export declare class SlovenskoRodneCislo {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SlovenskoRodneCislo;
    /**
     * Like {@link SlovenskoRodneCislo.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SlovenskoRodneCislo | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
