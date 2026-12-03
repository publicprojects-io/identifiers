/**
 * # Tax Identification Number — Spain
 *
 * Validate the Tax Identification Number of Spain (Código de Identificación Fiscal (CIF) / Número
 * de Identificación Fiscal (NIF)).
 *
 * Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used).
 * Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE
 * (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF
 * designates natural persons.
 *
 * **Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign
 * residents, the driving licence, and the social security card.
 *
 * | | |
 * |---|---|
 * | Country | Spain (España), ISO 3166 code `ES` |
 * | Identifier | Tax Identification Number |
 * | Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).
 *
 * ## Validation rules
 *
 * Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
 * the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have
 * other shapes and are not covered.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, EspanaCodigoDeIdentificacionFiscal } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";
 *
 * validate("12345678Z"); // { valid: true }
 * EspanaCodigoDeIdentificacionFiscal.parse("12345678Z").value; // "12345678Z"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `espana-codigo-de-identificacion-fiscal`:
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
 * Thrown by {@link EspanaCodigoDeIdentificacionFiscal.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Tax Identification Number (Spain): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("12345678Z"); // { valid: true }
 * validate("§2345678Z"); // { valid: false, error: "Characters" }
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
 * compact("12345678Z"); // "12345678Z"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Tax Identification Number (Spain) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link EspanaCodigoDeIdentificacionFiscal.parse} or {@link EspanaCodigoDeIdentificacionFiscal.tryParse}.
 */
export declare class EspanaCodigoDeIdentificacionFiscal {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): EspanaCodigoDeIdentificacionFiscal;
    /**
     * Like {@link EspanaCodigoDeIdentificacionFiscal.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): EspanaCodigoDeIdentificacionFiscal | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
