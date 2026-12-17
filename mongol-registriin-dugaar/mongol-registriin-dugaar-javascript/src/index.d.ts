/**
 * # Civil Registration Number — Mongolia
 *
 * Validate the Civil Registration Number of Mongolia (Регистрийн дугаар (Registriin dugaar)).
 *
 * Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
 * birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
 * even female) and a control digit whose algorithm is not published.
 *
 * **Where to find it:** Printed on the Mongolian citizen identity card, passport and birth
 * certificate, and on tax receipts.
 *
 * | | |
 * |---|---|
 * | Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
 * | Identifier | Civil Registration Number |
 * | Native name | Регистрийн дугаар (Registriin dugaar) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
 * birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
 * even female) and a control digit whose algorithm is not published.
 *
 * ## Validation rules
 *
 * Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
 * date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd
 * male, even female) and a control digit whose algorithm is not published.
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
 * import { validate, MongolRegistriinDugaar } from "@publicprojects/mongol-registriin-dugaar-with-javascript";
 *
 * validate("УБ90010112"); // { valid: true }
 * MongolRegistriinDugaar.parse("УБ90010112").value; // "УБ90010112"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `mongol-registriin-dugaar`: same rules,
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
 * Thrown by {@link MongolRegistriinDugaar.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Civil Registration Number (Mongolia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("УБ90010112"); // { valid: true }
 * validate("§Б90010112"); // { valid: false, error: "Characters" }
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
 * compact("УБ90010112"); // "УБ90010112"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Civil Registration Number (Mongolia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link MongolRegistriinDugaar.parse} or {@link MongolRegistriinDugaar.tryParse}.
 */
export declare class MongolRegistriinDugaar {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): MongolRegistriinDugaar;
    /**
     * Like {@link MongolRegistriinDugaar.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): MongolRegistriinDugaar | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
