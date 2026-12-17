/**
 * # Israeli Identity Number — Israel
 *
 * Validate the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10. Every resident registers with
 * a Kupat Cholim (statutory health fund) against this number.
 *
 * **Where to find it:** Printed on the Teudat Zehut identity card and required to register with a
 * Kupat Cholim (health fund) under Israel's National Health Insurance Law.
 *
 * | | |
 * |---|---|
 * | Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
 * | Identifier | Israeli Identity Number |
 * | Native name | תעודת זהות (Teudat Zehut) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10.
 *
 * ## Validation rules
 *
 * Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, YisraelTeudatZehut } from "@publicprojects/yisrael-teudat-zehut-with-javascript";
 *
 * validate("000000018"); // { valid: true }
 * YisraelTeudatZehut.parse("000000018").value; // "000000018"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `yisrael-teudat-zehut`: same rules, same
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
 * Thrown by {@link YisraelTeudatZehut.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Israeli Identity Number (Israel): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("000000018"); // { valid: true }
 * validate("§00000018"); // { valid: false, error: "Characters" }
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
 * compact("000000018"); // "000000018"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Israeli Identity Number (Israel) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link YisraelTeudatZehut.parse} or {@link YisraelTeudatZehut.tryParse}.
 */
export declare class YisraelTeudatZehut {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): YisraelTeudatZehut;
    /**
     * Like {@link YisraelTeudatZehut.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): YisraelTeudatZehut | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
