/**
 * # National Passport Number — Slovakia
 *
 * Validate the National Passport Number of Slovakia (Cestovný pas).
 *
 * Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a
 * ten-year validity.
 *
 * **Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports
 * simultaneously will only find the document number on the first one.
 *
 * | | |
 * |---|---|
 * | Country | Slovakia (Slovensko), ISO 3166 code `SK` |
 * | Identifier | National Passport Number |
 * | Native name | Cestovný pas |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.
 *
 * ## Validation rules
 *
 * Two upper-case letters followed by seven digits. No check digit is published.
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
 * import { validate, SlovenskoPas } from "@publicprojects/slovensko-pas-with-javascript";
 *
 * validate("AB1234567"); // { valid: true }
 * SlovenskoPas.parse("AB1234567").value; // "AB1234567"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `slovensko-pas`: same rules, same error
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
 * Thrown by {@link SlovenskoPas.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Passport Number (Slovakia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("AB1234567"); // { valid: true }
 * validate("§B1234567"); // { valid: false, error: "Characters" }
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
 * compact("AB1234567"); // "AB1234567"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Passport Number (Slovakia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SlovenskoPas.parse} or {@link SlovenskoPas.tryParse}.
 */
export declare class SlovenskoPas {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SlovenskoPas;
    /**
     * Like {@link SlovenskoPas.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SlovenskoPas | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
