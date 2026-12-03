/**
 * # Unique Identification Code (CUI) — Guatemala
 *
 * Validate the Unique Identification Code (CUI) of Guatemala (Código Único de Identificación
 * (CUI)).
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * **Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI)
 * issued by RENAP, and given at birth registration.
 *
 * | | |
 * |---|---|
 * | Country | Guatemala (Guatemala), ISO 3166 code `GT` |
 * | Identifier | Unique Identification Code (CUI) |
 * | Native name | Código Único de Identificación (CUI) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * ## Validation rules
 *
 * Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and
 * a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
 * department and the municipality are checked, not the check digit.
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
 * import { validate, GuatemalaCodigoUnicoDeIdentificacion } from "@publicprojects/guatemala-codigo-unico-de-identificacion-with-javascript";
 *
 * validate("2643 13860 0101"); // { valid: true }
 * GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101").value; // "2643138600101"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `guatemala-codigo-unico-de-identificacion`:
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
 * Thrown by {@link GuatemalaCodigoUnicoDeIdentificacion.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Unique Identification Code (CUI) (Guatemala): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("2643 13860 0101"); // { valid: true }
 * validate("§643 13860 0101"); // { valid: false, error: "Characters" }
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
 * compact("2643 13860 0101"); // "2643138600101"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Unique Identification Code (CUI) (Guatemala) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link GuatemalaCodigoUnicoDeIdentificacion.parse} or {@link GuatemalaCodigoUnicoDeIdentificacion.tryParse}.
 */
export declare class GuatemalaCodigoUnicoDeIdentificacion {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): GuatemalaCodigoUnicoDeIdentificacion;
    /**
     * Like {@link GuatemalaCodigoUnicoDeIdentificacion.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): GuatemalaCodigoUnicoDeIdentificacion | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
