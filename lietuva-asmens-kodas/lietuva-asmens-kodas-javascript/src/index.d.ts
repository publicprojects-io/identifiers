/**
 * # Personal Code — Lithuania
 *
 * Validate the Personal Code of Lithuania (Asmens kodas (AK)).
 *
 * Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in
 * the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth;
 * NNN is a serial number; and C is a Modulus-11 check digit.
 *
 * **Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence,
 * residence permit, and most government correspondence.
 *
 * | | |
 * |---|---|
 * | Country | Lithuania (Lietuva), ISO 3166 code `LT` |
 * | Identifier | Personal Code |
 * | Native name | Asmens kodas (AK) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD
 * is the date of birth, NNN is a serial, C is the check digit.
 *
 * ## Validation rules
 *
 * Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the
 * 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass
 * Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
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
 * import { validate, LietuvaAsmensKodas } from "@publicprojects/lietuva-asmens-kodas-with-javascript";
 *
 * validate("33309240064"); // { valid: true }
 * LietuvaAsmensKodas.parse("33309240064").value; // "33309240064"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `lietuva-asmens-kodas`: same rules, same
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
 * Thrown by {@link LietuvaAsmensKodas.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Personal Code (Lithuania): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("33309240064"); // { valid: true }
 * validate("§3309240064"); // { valid: false, error: "Characters" }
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
 * compact("33309240064"); // "33309240064"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Personal Code (Lithuania) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link LietuvaAsmensKodas.parse} or {@link LietuvaAsmensKodas.tryParse}.
 */
export declare class LietuvaAsmensKodas {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): LietuvaAsmensKodas;
    /**
     * Like {@link LietuvaAsmensKodas.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): LietuvaAsmensKodas | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
