/**
 * # Individual Healthcare Identifier (IHI) — Australia
 *
 * Validate the Individual Healthcare Identifier (IHI) of Australia (Individual Healthcare
 * Identifier (IHI)).
 *
 * Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving
 * healthcare in Australia, used to link records in My Health Record and other national digital
 * health services.
 *
 * **Where to find it:** Medicare online account, the My Health Record portal, hospital admission
 * paperwork, and clinical correspondence.
 *
 * | | |
 * |---|---|
 * | Country | Australia (Australia), ISO 3166 code `AU` |
 * | Identifier | Individual Healthcare Identifier (IHI) |
 * | Native name | Individual Healthcare Identifier (IHI) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 16 digits assigned by the Healthcare Identifiers Service.
 *
 * ## Validation rules
 *
 * Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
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
 * import { validate, AustraliaIndividualHealthcareIdentifier } from "@publicprojects/australia-individual-healthcare-identifier-with-javascript";
 *
 * validate("8003 6087 6543 2109"); // { valid: true }
 * AustraliaIndividualHealthcareIdentifier.parse("8003 6087 6543 2109").value; // "8003608765432109"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `australia-individual-healthcare-identifier`: same rules, same error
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
 * Thrown by {@link AustraliaIndividualHealthcareIdentifier.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Individual Healthcare Identifier (IHI) (Australia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("8003 6087 6543 2109"); // { valid: true }
 * validate("§003 6087 6543 2109"); // { valid: false, error: "Characters" }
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
 * compact("8003 6087 6543 2109"); // "8003608765432109"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Individual Healthcare Identifier (IHI) (Australia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link AustraliaIndividualHealthcareIdentifier.parse} or {@link AustraliaIndividualHealthcareIdentifier.tryParse}.
 */
export declare class AustraliaIndividualHealthcareIdentifier {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): AustraliaIndividualHealthcareIdentifier;
    /**
     * Like {@link AustraliaIndividualHealthcareIdentifier.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): AustraliaIndividualHealthcareIdentifier | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
