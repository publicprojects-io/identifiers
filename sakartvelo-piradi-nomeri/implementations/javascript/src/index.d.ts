/**
 * # Personal Number — Georgia
 *
 * Validate the Personal Number of Georgia (პირადი ნომერი (Piradi nomeri)).
 *
 * Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a
 * check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or
 * sex, and the check-digit formula is not published, so only the length and digits can be checked.
 * The same number is a citizen's tax identification number.
 *
 * **Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and
 * used as the tax number by the Revenue Service.
 *
 * | | |
 * |---|---|
 * | Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
 * | Identifier | Personal Number |
 * | Native name | პირადი ნომერი (Piradi nomeri) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a
 * check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or
 * sex, and the check-digit formula is not published, so only the length and digits can be checked.
 * The same number is a citizen's tax identification number.
 *
 * ## Validation rules
 *
 * Eleven digits, the personal number: an administrative-unit code, a check digit, a
 * territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the
 * check-digit formula is not published, so only the length and the digits are checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, SakartveloPiradiNomeri } from "@publicprojects/sakartvelo-piradi-nomeri-with-javascript";
 *
 * validate("01001012345"); // { valid: true }
 * SakartveloPiradiNomeri.parse("01001012345").value; // "01001012345"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `sakartvelo-piradi-nomeri`: same rules,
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
 * Thrown by {@link SakartveloPiradiNomeri.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Personal Number (Georgia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("01001012345"); // { valid: true }
 * validate("§1001012345"); // { valid: false, error: "Characters" }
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
 * compact("01001012345"); // "01001012345"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Personal Number (Georgia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link SakartveloPiradiNomeri.parse} or {@link SakartveloPiradiNomeri.tryParse}.
 */
export declare class SakartveloPiradiNomeri {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): SakartveloPiradiNomeri;
    /**
     * Like {@link SakartveloPiradiNomeri.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): SakartveloPiradiNomeri | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
