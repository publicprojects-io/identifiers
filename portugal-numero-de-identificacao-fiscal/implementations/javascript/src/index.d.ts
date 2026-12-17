/**
 * # Tax Identification Number (NIF) — Portugal
 *
 * Validate the Tax Identification Number (NIF) of Portugal (Número de Identificação Fiscal (NIF)).
 *
 * Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes
 * the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to
 * withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71
 * non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated
 * by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders
 * (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents
 * without permanent establishment; 99 civil societies without legal personality.
 *
 * **Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil
 * identification number), tax invoices, employer/contract documents, and the Portal das Finanças.
 *
 * | | |
 * |---|---|
 * | Country | Portugal (Portugal), ISO 3166 code `PT` |
 * | Identifier | Tax Identification Number (NIF) |
 * | Native name | Número de Identificação Fiscal (NIF) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident
 * citizen, 5 legal person, etc.).
 *
 * ## Validation rules
 *
 * Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10
 * or 11.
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
 * import { validate, PortugalNumeroDeIdentificacaoFiscal } from "@publicprojects/portugal-numero-de-identificacao-fiscal-with-javascript";
 *
 * validate("123456789"); // { valid: true }
 * PortugalNumeroDeIdentificacaoFiscal.parse("123456789").value; // "123456789"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `portugal-numero-de-identificacao-fiscal`:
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
 * Thrown by {@link PortugalNumeroDeIdentificacaoFiscal.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Tax Identification Number (NIF) (Portugal): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("123456789"); // { valid: true }
 * validate("§23456789"); // { valid: false, error: "Characters" }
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
 * compact("123456789"); // "123456789"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Tax Identification Number (NIF) (Portugal) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link PortugalNumeroDeIdentificacaoFiscal.parse} or {@link PortugalNumeroDeIdentificacaoFiscal.tryParse}.
 */
export declare class PortugalNumeroDeIdentificacaoFiscal {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): PortugalNumeroDeIdentificacaoFiscal;
    /**
     * Like {@link PortugalNumeroDeIdentificacaoFiscal.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): PortugalNumeroDeIdentificacaoFiscal | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
