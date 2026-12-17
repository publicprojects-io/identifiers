/**
 * # National Register Number (NRN) — Belgium
 *
 * Validate the National Register Number (NRN) of Belgium (Numéro de Registre National /
 * Rijksregisternummer (NRN)).
 *
 * Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
 * ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
 *
 * **Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport,
 * residence permit, and tax/health correspondence.
 *
 * | | |
 * |---|---|
 * | Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
 * | Identifier | National Register Number (NRN) |
 * | Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number
 * (uneven for men, even for women) and the last 2 a check digit.
 *
 * ## Validation rules
 *
 * Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
 * equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
 * 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for
 * an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
 * issued.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, BelgiqueNumeroDeRegistreNational } from "@publicprojects/belgique-numero-de-registre-national-with-javascript";
 *
 * validate("85.07.30-033.28"); // { valid: true }
 * BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28").value; // "85073003328"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `belgique-numero-de-registre-national`:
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
 * Thrown by {@link BelgiqueNumeroDeRegistreNational.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Register Number (NRN) (Belgium): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("85.07.30-033.28"); // { valid: true }
 * validate("§5.07.30-033.28"); // { valid: false, error: "Characters" }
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
 * compact("85.07.30-033.28"); // "85073003328"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Register Number (NRN) (Belgium) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link BelgiqueNumeroDeRegistreNational.parse} or {@link BelgiqueNumeroDeRegistreNational.tryParse}.
 */
export declare class BelgiqueNumeroDeRegistreNational {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): BelgiqueNumeroDeRegistreNational;
    /**
     * Like {@link BelgiqueNumeroDeRegistreNational.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): BelgiqueNumeroDeRegistreNational | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
