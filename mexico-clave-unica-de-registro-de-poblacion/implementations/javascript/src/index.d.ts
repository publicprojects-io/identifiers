/**
 * # Unique Population Registry Code (CURP) — Mexico
 *
 * Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
 * Población (CURP)).
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each of the first surname, second surname, and given name; then a disambiguating character and a
 * trailing check digit. Required to register with IMSS, ISSSTE, and other public health
 * institutions.
 *
 * **Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity
 * documents including the INE voter card and (for minors) birth certificates.
 *
 * | | |
 * |---|---|
 * | Country | Mexico (México), ISO 3166 code `MX` |
 * | Identifier | Unique Population Registry Code (CURP) |
 * | Native name | Clave Única de Registro de Población (CURP) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each surname and the given name; then a disambiguating character and a trailing check digit.
 *
 * ## Validation rules
 *
 * Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
 * import { validate, MexicoClaveUnicaDeRegistroDePoblacion } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";
 *
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00").value; // "GODE561231HDFRRN00"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `mexico-clave-unica-de-registro-de-poblacion`: same rules, same error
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
 * Thrown by {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Unique Population Registry Code (CURP) (Mexico): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("GODE561231HDFRRN00"); // { valid: true }
 * validate("§ODE561231HDFRRN00"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (none; the value is taken exactly as
 * given); nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("GODE561231HDFRRN00"); // "GODE561231HDFRRN00"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Unique Population Registry Code (CURP) (Mexico) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link MexicoClaveUnicaDeRegistroDePoblacion.parse} or {@link MexicoClaveUnicaDeRegistroDePoblacion.tryParse}.
 */
export declare class MexicoClaveUnicaDeRegistroDePoblacion {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): MexicoClaveUnicaDeRegistroDePoblacion;
    /**
     * Like {@link MexicoClaveUnicaDeRegistroDePoblacion.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): MexicoClaveUnicaDeRegistroDePoblacion | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
