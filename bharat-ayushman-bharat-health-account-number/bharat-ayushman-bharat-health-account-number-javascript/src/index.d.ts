/**
 * # Ayushman Bharat Health Account (ABHA) Number — India
 *
 * Validate the Ayushman Bharat Health Account (ABHA) Number of India (आयुष्मान भारत स्वास्थ्य खाता
 * संख्या (ABHA Number)).
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the
 * Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and
 * digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.
 *
 * **Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked
 * for at hospital and clinic registration.
 *
 * | | |
 * |---|---|
 * | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
 * | Identifier | Ayushman Bharat Health Account (ABHA) Number |
 * | Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the
 * Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and
 * digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.
 *
 * ## Validation rules
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number
 * issued by the National Health Authority. No check-digit algorithm is published, so only the
 * length and the digits are checked. Not the ABHA address (name@abdm).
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
 * import { validate, BharatAyushmanBharatHealthAccountNumber } from "@publicprojects/bharat-ayushman-bharat-health-account-number-with-javascript";
 *
 * validate("12-3456-7890-1234"); // { valid: true }
 * BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234").value; // "12345678901234"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `bharat-ayushman-bharat-health-account-number`: same rules, same error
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
 * Thrown by {@link BharatAyushmanBharatHealthAccountNumber.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Ayushman Bharat Health Account (ABHA) Number (India): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("12-3456-7890-1234"); // { valid: true }
 * validate("§2-3456-7890-1234"); // { valid: false, error: "Characters" }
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
 * compact("12-3456-7890-1234"); // "12345678901234"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Ayushman Bharat Health Account (ABHA) Number (India) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link BharatAyushmanBharatHealthAccountNumber.parse} or {@link BharatAyushmanBharatHealthAccountNumber.tryParse}.
 */
export declare class BharatAyushmanBharatHealthAccountNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): BharatAyushmanBharatHealthAccountNumber;
    /**
     * Like {@link BharatAyushmanBharatHealthAccountNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): BharatAyushmanBharatHealthAccountNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
