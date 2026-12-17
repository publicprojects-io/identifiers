/**
 * # Taxpayer Registration Card Number (RNOKPP) — Ukraine
 *
 * Validate the Taxpayer Registration Card Number (RNOKPP) of Ukraine (Реєстраційний номер облікової
 * картки платника податків (РНОКПП)).
 *
 * Ten digits. The first five encode date of birth as the number of days elapsed since 1 January
 * 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex
 * (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm
 * over the first nine digits.
 *
 * **Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and
 * required for employment, banking, and Ukraine's mandatory state social (including health)
 * insurance records.
 *
 * | | |
 * |---|---|
 * | Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
 * | Identifier | Taxpayer Registration Card Number (RNOKPP) |
 * | Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Ten digits. The first five encode date of birth as the number of days elapsed since 1 January
 * 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex
 * (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm
 * over the first nine digits.
 *
 * ## Validation rules
 *
 * Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.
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
 * import { validate, UkrayinaRnokpp } from "@publicprojects/ukrayina-rnokpp-with-javascript";
 *
 * validate("3006321856"); // { valid: true }
 * UkrayinaRnokpp.parse("3006321856").value; // "3006321856"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `ukrayina-rnokpp`: same rules, same error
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
 * Thrown by {@link UkrayinaRnokpp.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Taxpayer Registration Card Number (RNOKPP) (Ukraine): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("3006321856"); // { valid: true }
 * validate("§006321856"); // { valid: false, error: "Characters" }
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
 * compact("3006321856"); // "3006321856"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Taxpayer Registration Card Number (RNOKPP) (Ukraine) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link UkrayinaRnokpp.parse} or {@link UkrayinaRnokpp.tryParse}.
 */
export declare class UkrayinaRnokpp {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): UkrayinaRnokpp;
    /**
     * Like {@link UkrayinaRnokpp.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): UkrayinaRnokpp | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
