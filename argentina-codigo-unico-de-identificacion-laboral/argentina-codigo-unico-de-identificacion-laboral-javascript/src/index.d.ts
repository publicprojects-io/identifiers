/**
 * # Unique Labour Identification Code (CUIL) — Argentina
 *
 * Validate the Unique Labour Identification Code (CUIL) of Argentina (Código Único de
 * Identificación Laboral (CUIL)).
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * **Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to
 * register with an obra social (health-insurance fund) and for all employment and pension records.
 *
 * | | |
 * |---|---|
 * | Country | Argentina (Argentina), ISO 3166 code `AR` |
 * | Identifier | Unique Labour Identification Code (CUIL) |
 * | Native name | Código Único de Identificación Laboral (CUIL) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
 * male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
 * (national identity document) number, and a Modulus-11 check digit computed over the ten preceding
 * digits.
 *
 * ## Validation rules
 *
 * Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
 * weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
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
 * import { validate, ArgentinaCodigoUnicoDeIdentificacionLaboral } from "@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-javascript";
 *
 * validate("20-12345678-6"); // { valid: true }
 * ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6").value; // "20123456786"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `argentina-codigo-unico-de-identificacion-laboral`: same rules, same error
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
 * Thrown by {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Unique Labour Identification Code (CUIL) (Argentina): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("20-12345678-6"); // { valid: true }
 * validate("§0-12345678-6"); // { valid: false, error: "Characters" }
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
 * compact("20-12345678-6"); // "20123456786"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Unique Labour Identification Code (CUIL) (Argentina) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse} or {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse}.
 */
export declare class ArgentinaCodigoUnicoDeIdentificacionLaboral {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): ArgentinaCodigoUnicoDeIdentificacionLaboral;
    /**
     * Like {@link ArgentinaCodigoUnicoDeIdentificacionLaboral.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): ArgentinaCodigoUnicoDeIdentificacionLaboral | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
