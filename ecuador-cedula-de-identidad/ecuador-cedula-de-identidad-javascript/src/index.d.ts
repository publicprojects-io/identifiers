/**
 * # Identity Card Number — Ecuador
 *
 * Validate the Identity Card Number of Ecuador (Cédula de Identidad).
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * **Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked
 * for by the IESS social-security institute, banks and government services.
 *
 * | | |
 * |---|---|
 * | Country | Ecuador (Ecuador), ISO 3166 code `EC` |
 * | Identifier | Identity Card Number |
 * | Native name | Cédula de Identidad |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
 * below 6 for a natural person, six more digits, and a check digit. The first nine digits are
 * multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
 * the check digit brings the sum to the next multiple of 10.
 *
 * ## Validation rules
 *
 * Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
 * 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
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
 * import { validate, EcuadorCedulaDeIdentidad } from "@publicprojects/ecuador-cedula-de-identidad-with-javascript";
 *
 * validate("1710034065"); // { valid: true }
 * EcuadorCedulaDeIdentidad.parse("1710034065").value; // "1710034065"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `ecuador-cedula-de-identidad`: same rules,
 * same error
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
 * Thrown by {@link EcuadorCedulaDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Identity Card Number (Ecuador): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1710034065"); // { valid: true }
 * validate("§710034065"); // { valid: false, error: "Characters" }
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
 * compact("1710034065"); // "1710034065"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Identity Card Number (Ecuador) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link EcuadorCedulaDeIdentidad.parse} or {@link EcuadorCedulaDeIdentidad.tryParse}.
 */
export declare class EcuadorCedulaDeIdentidad {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): EcuadorCedulaDeIdentidad;
    /**
     * Like {@link EcuadorCedulaDeIdentidad.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): EcuadorCedulaDeIdentidad | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
