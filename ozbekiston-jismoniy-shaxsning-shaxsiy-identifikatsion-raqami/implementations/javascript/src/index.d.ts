/**
 * # Personal Identification Number of an Individual (PINFL) — Uzbekistan
 *
 * Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan (Jismoniy
 * shaxsning shaxsiy identifikatsion raqami (JShShIR)).
 *
 * Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
 * from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
 * district, a three-digit sequence and a final check digit. The check-digit formula is not
 * published, so check the length, the digits and the first digit's range.
 *
 * **Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the
 * passport, and used as the personal tax number.
 *
 * | | |
 * |---|---|
 * | Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
 * | Identifier | Personal Identification Number of an Individual (PINFL) |
 * | Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
 * from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
 * district, a three-digit sequence and a final check digit. The check-digit formula is not
 * published, so check the length, the digits and the first digit's range.
 *
 * ## Validation rules
 *
 * Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth,
 * the issuing district, a sequence and a check digit. The check-digit formula is not published, so
 * the length, the digits and the first digit's range are checked.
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
 * import { validate, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-javascript";
 *
 * validate("31234567890123"); // { valid: true }
 * OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123").value; // "31234567890123"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`: same rules, same error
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
 * Thrown by {@link OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Personal Identification Number of an Individual (PINFL) (Uzbekistan): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("31234567890123"); // { valid: true }
 * validate("§1234567890123"); // { valid: false, error: "Characters" }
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
 * compact("31234567890123"); // "31234567890123"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Personal Identification Number of an Individual (PINFL) (Uzbekistan) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse} or {@link OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.tryParse}.
 */
export declare class OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;
    /**
     * Like {@link OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
