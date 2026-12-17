/**
 * # Personal Identification Number (PIN) — Kyrgyzstan
 *
 * Validate the Personal Identification Number (PIN) of Kyrgyzstan (Жеке идентификациялык номер /
 * Персональный идентификационный номер (ПИН)).
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * **Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth
 * certificates; used as the tax number on tax and social-insurance documents.
 *
 * | | |
 * |---|---|
 * | Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
 * | Identifier | Personal Identification Number (PIN) |
 * | Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN).
 *
 * ## Validation rules
 *
 * Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration
 * sign, a three-digit serial and a check digit whose algorithm is not published. The same number is
 * the individual's tax number (INN); a legal entity's begins with 0.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, KyrgyzstanZhekeIdentifikatsiyalykNomer } from "@publicprojects/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-javascript";
 *
 * validate("21501199010012"); // { valid: true }
 * KyrgyzstanZhekeIdentifikatsiyalykNomer.parse("21501199010012").value; // "21501199010012"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `kyrgyzstan-zheke-identifikatsiyalyk-nomer`: same rules, same error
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
 * Thrown by {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Personal Identification Number (PIN) (Kyrgyzstan): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("21501199010012"); // { valid: true }
 * validate("§1501199010012"); // { valid: false, error: "Characters" }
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
 * compact("21501199010012"); // "21501199010012"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Personal Identification Number (PIN) (Kyrgyzstan) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse} or {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.tryParse}.
 */
export declare class KyrgyzstanZhekeIdentifikatsiyalykNomer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): KyrgyzstanZhekeIdentifikatsiyalykNomer;
    /**
     * Like {@link KyrgyzstanZhekeIdentifikatsiyalykNomer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): KyrgyzstanZhekeIdentifikatsiyalykNomer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
