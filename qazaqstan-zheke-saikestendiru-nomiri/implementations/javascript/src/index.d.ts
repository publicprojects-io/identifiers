/**
 * # Individual Identification Number (IIN) — Kazakhstan
 *
 * Validate the Individual Identification Number (IIN) of Kazakhstan (Жеке сәйкестендіру нөмірі, ЖСН
 * (Jeke säikestendıru nömırı)).
 *
 * Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
 * a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
 * modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is
 * 10 again the number is not issued.
 *
 * **Where to find it:** Printed on the identity card and passport, and used as the personal tax
 * number and in every eGov service.
 *
 * | | |
 * |---|---|
 * | Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
 * | Identifier | Individual Identification Number (IIN) |
 * | Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
 * a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
 * modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is
 * 10 again the number is not issued.
 *
 * ## Validation rules
 *
 * Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
 * and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11,
 * or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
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
 * import { validate, QazaqstanZhekeSaikestendiruNomiri } from "@publicprojects/qazaqstan-zheke-saikestendiru-nomiri-with-javascript";
 *
 * validate("950101300016"); // { valid: true }
 * QazaqstanZhekeSaikestendiruNomiri.parse("950101300016").value; // "950101300016"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `qazaqstan-zheke-saikestendiru-nomiri`:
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
 * Thrown by {@link QazaqstanZhekeSaikestendiruNomiri.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Individual Identification Number (IIN) (Kazakhstan): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("950101300016"); // { valid: true }
 * validate("§50101300016"); // { valid: false, error: "Characters" }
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
 * compact("950101300016"); // "950101300016"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Individual Identification Number (IIN) (Kazakhstan) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link QazaqstanZhekeSaikestendiruNomiri.parse} or {@link QazaqstanZhekeSaikestendiruNomiri.tryParse}.
 */
export declare class QazaqstanZhekeSaikestendiruNomiri {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): QazaqstanZhekeSaikestendiruNomiri;
    /**
     * Like {@link QazaqstanZhekeSaikestendiruNomiri.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): QazaqstanZhekeSaikestendiruNomiri | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
