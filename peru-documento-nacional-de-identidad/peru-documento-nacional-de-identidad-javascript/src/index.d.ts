/**
 * # National Identity Document (DNI) — Peru
 *
 * Validate the National Identity Document (DNI) of Peru (Documento Nacional de Identidad (DNI)).
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * **Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in
 * almost every dealing with the state, a bank or a health service.
 *
 * | | |
 * |---|---|
 * | Country | Peru (Perú), ISO 3166 code `PE` |
 * | Identifier | National Identity Document (DNI) |
 * | Native name | Documento Nacional de Identidad (DNI) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
 * character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
 * the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
 * "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.
 *
 * ## Validation rules
 *
 * Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
 * sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
 * of `KJIHGFEDCBA`; either is accepted.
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
 * import { validate, PeruDocumentoNacionalDeIdentidad } from "@publicprojects/peru-documento-nacional-de-identidad-with-javascript";
 *
 * validate("10117410-2"); // { valid: true }
 * PeruDocumentoNacionalDeIdentidad.parse("10117410-2").value; // "101174102"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `peru-documento-nacional-de-identidad`:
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
 * Thrown by {@link PeruDocumentoNacionalDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a National Identity Document (DNI) (Peru): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("10117410-2"); // { valid: true }
 * validate("§0117410-2"); // { valid: false, error: "Characters" }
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
 * compact("10117410-2"); // "101174102"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A National Identity Document (DNI) (Peru) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PeruDocumentoNacionalDeIdentidad.parse} or {@link PeruDocumentoNacionalDeIdentidad.tryParse}.
 */
export declare class PeruDocumentoNacionalDeIdentidad {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PeruDocumentoNacionalDeIdentidad;
    /**
     * Like {@link PeruDocumentoNacionalDeIdentidad.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PeruDocumentoNacionalDeIdentidad | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
