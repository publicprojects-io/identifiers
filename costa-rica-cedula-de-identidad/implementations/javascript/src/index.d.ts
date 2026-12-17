/**
 * # Identity Card Number — Costa Rica
 *
 * Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona Física)).
 *
 * A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * **Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and
 * used for tax, banking and health services.
 *
 * | | |
 * |---|---|
 * | Country | Costa Rica (Costa Rica), ISO 3166 code `CR` |
 * | Identifier | Identity Card Number |
 * | Native name | Cédula de Identidad (Cédula de Persona Física) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * ## Validation rules
 *
 * A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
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
 * import { validate, CostaRicaCedulaDeIdentidad } from "@publicprojects/costa-rica-cedula-de-identidad-with-javascript";
 *
 * validate("1-0613-0584"); // { valid: true }
 * CostaRicaCedulaDeIdentidad.parse("1-0613-0584").value; // "106130584"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `costa-rica-cedula-de-identidad`: same
 * rules, same error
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
 * Thrown by {@link CostaRicaCedulaDeIdentidad.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Identity Card Number (Costa Rica): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1-0613-0584"); // { valid: true }
 * validate("§-0613-0584"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (keeps nothing but digits; the
 * written form P-TTTT-AAAA is checked part by part); nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("1-0613-0584"); // "106130584"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Identity Card Number (Costa Rica) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link CostaRicaCedulaDeIdentidad.parse} or {@link CostaRicaCedulaDeIdentidad.tryParse}.
 */
export declare class CostaRicaCedulaDeIdentidad {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): CostaRicaCedulaDeIdentidad;
    /**
     * Like {@link CostaRicaCedulaDeIdentidad.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): CostaRicaCedulaDeIdentidad | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
