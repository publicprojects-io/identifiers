/**
 * # Tax Identification Number (NIP) — Poland
 *
 * Validate the Tax Identification Number (NIP) of Poland (Numer Identyfikacji Podatkowej (NIP)).
 *
 * Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax
 * administration to identify a person or organisation for tax purposes.
 *
 * **Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by
 * investment firms), invoices, and contracts.
 *
 * | | |
 * |---|---|
 * | Country | Poland (Polska), ISO 3166 code `PL` |
 * | Identifier | Tax Identification Number (NIP) |
 * | Native name | Numer Identyfikacji Podatkowej (NIP) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 numeric digits used for tax identification.
 *
 * ## Validation rules
 *
 * Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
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
 * import { validate, PolskaNumerIdentyfikacjiPodatkowej } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";
 *
 * validate("123-456-32-18"); // { valid: true }
 * PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18").value; // "1234563218"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `polska-numer-identyfikacji-podatkowej`:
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
 * Thrown by {@link PolskaNumerIdentyfikacjiPodatkowej.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Tax Identification Number (NIP) (Poland): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("123-456-32-18"); // { valid: true }
 * validate("§23-456-32-18"); // { valid: false, error: "Characters" }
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
 * compact("123-456-32-18"); // "1234563218"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Tax Identification Number (NIP) (Poland) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PolskaNumerIdentyfikacjiPodatkowej.parse} or {@link PolskaNumerIdentyfikacjiPodatkowej.tryParse}.
 */
export declare class PolskaNumerIdentyfikacjiPodatkowej {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PolskaNumerIdentyfikacjiPodatkowej;
    /**
     * Like {@link PolskaNumerIdentyfikacjiPodatkowej.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PolskaNumerIdentyfikacjiPodatkowej | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
