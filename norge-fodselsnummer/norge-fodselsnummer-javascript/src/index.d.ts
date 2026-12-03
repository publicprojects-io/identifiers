/**
 * # Birth Number / 11-digit Personal ID — Norway
 *
 * Validate the Birth Number / 11-digit Personal ID of Norway (Fødselsnummer).
 *
 * Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
 * personal/serial number — odd for males, even for females. The final two digits are check digits
 * computed using a weighted Modulus-11.
 *
 * **Where to find it:** Norwegian passport, national ID card, driving licence, bank cards,
 * payslips, and the Altinn government portal.
 *
 * | | |
 * |---|---|
 * | Country | Norway (Norge), ISO 3166 code `NO` |
 * | Identifier | Birth Number / 11-digit Personal ID |
 * | Native name | Fødselsnummer |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 11 digits where the first 6 represent the date of birth (DDMMYY).
 *
 * ## Validation rules
 *
 * Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3
 * 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10
 * is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first
 * digit of the month. The century comes from the individual number and the year.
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
 * import { validate, NorgeFodselsnummer } from "@publicprojects/norge-fodselsnummer-with-javascript";
 *
 * validate("01010750160"); // { valid: true }
 * NorgeFodselsnummer.parse("01010750160").value; // "01010750160"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `norge-fodselsnummer`: same rules, same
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
 * Thrown by {@link NorgeFodselsnummer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Birth Number / 11-digit Personal ID (Norway): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("01010750160"); // { valid: true }
 * validate("§1010750160"); // { valid: false, error: "Characters" }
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
 * compact("01010750160"); // "01010750160"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Birth Number / 11-digit Personal ID (Norway) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link NorgeFodselsnummer.parse} or {@link NorgeFodselsnummer.tryParse}.
 */
export declare class NorgeFodselsnummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): NorgeFodselsnummer;
    /**
     * Like {@link NorgeFodselsnummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): NorgeFodselsnummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
