/**
 * # French Social Security Number (NIR) — France
 *
 * Validate the French Social Security Number (NIR) of France (Numéro d'Identification au Répertoire
 * (NIR)).
 *
 * Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * **Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health
 * portal, France Connect, and pension correspondence.
 *
 * | | |
 * |---|---|
 * | Country | France (France), ISO 3166 code `FR` |
 * | Identifier | French Social Security Number (NIR) |
 * | Native name | Numéro d'Identification au Répertoire (NIR) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month,
 * department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check
 * key.
 *
 * ## Validation rules
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * import { validate, FranceNumeroDIdentificationAuRepertoire } from "@publicprojects/france-numero-d-identification-au-repertoire-with-javascript";
 *
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value; // "255081416802538"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `france-numero-d-identification-au-repertoire`: same rules, same error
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
 * Thrown by {@link FranceNumeroDIdentificationAuRepertoire.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a French Social Security Number (NIR) (France): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * validate("§ 55 08 14 168 025 38"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's
 * 2A and 2B must be upper case); nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("2 55 08 14 168 025 38"); // "255081416802538"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A French Social Security Number (NIR) (France) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link FranceNumeroDIdentificationAuRepertoire.parse} or {@link FranceNumeroDIdentificationAuRepertoire.tryParse}.
 */
export declare class FranceNumeroDIdentificationAuRepertoire {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): FranceNumeroDIdentificationAuRepertoire;
    /**
     * Like {@link FranceNumeroDIdentificationAuRepertoire.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): FranceNumeroDIdentificationAuRepertoire | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
