/**
 * # Citizen Service Number (BSN) — Netherlands
 *
 * Validate the Citizen Service Number (BSN) of Netherlands (Burgerservicenummer (BSN)).
 *
 * Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie
 * Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style)
 * algorithm, and required for all dealings with the Dutch government.
 *
 * **Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving
 * licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.
 *
 * | | |
 * |---|---|
 * | Country | Netherlands (Nederland), ISO 3166 code `NL` |
 * | Identifier | Citizen Service Number (BSN) |
 * | Native name | Burgerservicenummer (BSN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 9-digit number issued via the Personal Records Database (BRP); validated with a variant of the
 * eleven-test (Luhn) algorithm.
 *
 * ## Validation rules
 *
 * Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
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
 * import { validate, NederlandBurgerserviceNummer } from "@publicprojects/nederland-burgerservice-nummer-with-javascript";
 *
 * validate("111222333"); // { valid: true }
 * NederlandBurgerserviceNummer.parse("111222333").value; // "111222333"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `nederland-burgerservice-nummer`: same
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
 * Thrown by {@link NederlandBurgerserviceNummer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Citizen Service Number (BSN) (Netherlands): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("111222333"); // { valid: true }
 * validate("§11222333"); // { valid: false, error: "Characters" }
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
 * compact("111222333"); // "111222333"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Citizen Service Number (BSN) (Netherlands) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link NederlandBurgerserviceNummer.parse} or {@link NederlandBurgerserviceNummer.tryParse}.
 */
export declare class NederlandBurgerserviceNummer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): NederlandBurgerserviceNummer;
    /**
     * Like {@link NederlandBurgerserviceNummer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): NederlandBurgerserviceNummer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
