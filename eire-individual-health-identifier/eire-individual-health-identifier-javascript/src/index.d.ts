/**
 * # Individual Health Identifier (IHI) — Eire
 *
 * Validate the Individual Health Identifier (IHI) of Eire (Individual Health Identifier (IHI)).
 *
 * Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the
 * Health Service Executive (HSE) to uniquely identify every person using a health or social care
 * service in Eire.
 *
 * **Where to find it:** HSE correspondence, hospital and GP appointment letters, the National
 * Shared Care Record, and patient-facing portals.
 *
 * | | |
 * |---|---|
 * | Country | Eire (Éire / Eire), ISO 3166 code `IE` |
 * | Identifier | Individual Health Identifier (IHI) |
 * | Native name | Individual Health Identifier (IHI) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * 10-digit lifelong identifier issued by the Health Service Executive (HSE); no published
 * check-digit algorithm.
 *
 * ## Validation rules
 *
 * Ten digits. The Health Service Executive does not publish a check algorithm.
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
 * import { validate, EireIndividualHealthIdentifier } from "@publicprojects/eire-individual-health-identifier-with-javascript";
 *
 * validate("1234567890"); // { valid: true }
 * EireIndividualHealthIdentifier.parse("1234567890").value; // "1234567890"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `eire-individual-health-identifier`: same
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
 * Thrown by {@link EireIndividualHealthIdentifier.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Individual Health Identifier (IHI) (Eire): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1234567890"); // { valid: true }
 * validate("§234567890"); // { valid: false, error: "Characters" }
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
 * compact("1234567890"); // "1234567890"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Individual Health Identifier (IHI) (Eire) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link EireIndividualHealthIdentifier.parse} or {@link EireIndividualHealthIdentifier.tryParse}.
 */
export declare class EireIndividualHealthIdentifier {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): EireIndividualHealthIdentifier;
    /**
     * Like {@link EireIndividualHealthIdentifier.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): EireIndividualHealthIdentifier | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
