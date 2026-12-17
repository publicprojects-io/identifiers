/**
 * # Social Security Identification Sign (TAJ) — Hungary
 *
 * Validate the Social Security Identification Sign (TAJ) of Hungary (Társadalombiztosítási
 * Azonosító Jel (TAJ)).
 *
 * Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial
 * number; the ninth is a check digit computed by multiplying the first eight digits by alternating
 * weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to
 * Hungary, distinct from Luhn.
 *
 * **Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and
 * hospital admission under Hungary's National Health Insurance Fund (NEAK).
 *
 * | | |
 * |---|---|
 * | Country | Hungary (Magyarország), ISO 3166 code `HU` |
 * | Identifier | Social Security Identification Sign (TAJ) |
 * | Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial
 * number; the ninth is a check digit computed by multiplying the first eight digits by alternating
 * weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to
 * Hungary, distinct from Luhn.
 *
 * ## Validation rules
 *
 * Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.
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
 * import { validate, MagyarorszagTajSzam } from "@publicprojects/magyarorszag-taj-szam-with-javascript";
 *
 * validate("111 111 110"); // { valid: true }
 * MagyarorszagTajSzam.parse("111 111 110").value; // "111111110"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `magyarorszag-taj-szam`: same rules, same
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
 * Thrown by {@link MagyarorszagTajSzam.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Social Security Identification Sign (TAJ) (Hungary): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("111 111 110"); // { valid: true }
 * validate("§11 111 110"); // { valid: false, error: "Characters" }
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
 * compact("111 111 110"); // "111111110"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Social Security Identification Sign (TAJ) (Hungary) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link MagyarorszagTajSzam.parse} or {@link MagyarorszagTajSzam.tryParse}.
 */
export declare class MagyarorszagTajSzam {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): MagyarorszagTajSzam;
    /**
     * Like {@link MagyarorszagTajSzam.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): MagyarorszagTajSzam | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
