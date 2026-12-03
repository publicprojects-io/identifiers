/**
 * # MyKad Number (NRIC) — Malaysia
 *
 * Validate the MyKad Number (NRIC) of Malaysia (Nombor Kad Pengenalan (MyKad)).
 *
 * Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit
 * code for the place of birth (a state or a country), and a four-digit serial whose last digit is
 * odd for a male and even for a female. There is no check digit.
 *
 * **Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks,
 * schools, employers and government services.
 *
 * | | |
 * |---|---|
 * | Country | Malaysia (Malaysia), ISO 3166 code `MY` |
 * | Identifier | MyKad Number (NRIC) |
 * | Native name | Nombor Kad Pengenalan (MyKad) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit
 * code for the place of birth (a state or a country), and a four-digit serial whose last digit is
 * odd for a male and even for a female. There is no check digit.
 *
 * ## Validation rules
 *
 * Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date
 * (its century is not encoded) is the only rule.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, MalaysiaKadPengenalan } from "@publicprojects/malaysia-kad-pengenalan-with-javascript";
 *
 * validate("800101-14-5678"); // { valid: true }
 * MalaysiaKadPengenalan.parse("800101-14-5678").value; // "800101145678"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `malaysia-kad-pengenalan`: same rules, same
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
 * Thrown by {@link MalaysiaKadPengenalan.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a MyKad Number (NRIC) (Malaysia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("800101-14-5678"); // { valid: true }
 * validate("§00101-14-5678"); // { valid: false, error: "Characters" }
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
 * compact("800101-14-5678"); // "800101145678"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A MyKad Number (NRIC) (Malaysia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link MalaysiaKadPengenalan.parse} or {@link MalaysiaKadPengenalan.tryParse}.
 */
export declare class MalaysiaKadPengenalan {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): MalaysiaKadPengenalan;
    /**
     * Like {@link MalaysiaKadPengenalan.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): MalaysiaKadPengenalan | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
