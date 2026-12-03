/**
 * # Italian Fiscal Code (CF) — Italy
 *
 * Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
 *
 * Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
 * letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
 * for women), place of birth (4-character Belfiore code), and a final check letter. Example:
 * RSSMRA62B25E205I.
 *
 * **Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service
 * card), which carries the fiscal code on a magnetic stripe.
 *
 * | | |
 * |---|---|
 * | Country | Italy (Italia), ISO 3166 code `IT` |
 * | Identifier | Italian Fiscal Code (CF) |
 * | Native name | Codice Fiscale (CF) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth
 * and sex, 4 encoding place of birth, and 1 check character.
 *
 * ## Validation rules
 *
 * Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
 * day (plus 40 for a woman), the place code, and a check letter from the odd and even position
 * tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
 * before the date is checked.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, ItaliaCodiceFiscale } from "@publicprojects/italia-codice-fiscale-with-javascript";
 *
 * validate("RSSMRA85T10A562S"); // { valid: true }
 * ItaliaCodiceFiscale.parse("RSSMRA85T10A562S").value; // "RSSMRA85T10A562S"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `italia-codice-fiscale`: same rules, same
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
 * Thrown by {@link ItaliaCodiceFiscale.parse} for a value that {@link validate} rejects. Its `kind` names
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
 * Validates a Italian Fiscal Code (CF) (Italy): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("RSSMRA85T10A562S"); // { valid: true }
 * validate("§SSMRA85T10A562S"); // { valid: false, error: "Characters" }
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
 * The identifier as the validator reads it: separators removed (removes spaces only); nothing else
 * is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("RSSMRA85T10A562S"); // "RSSMRA85T10A562S"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Italian Fiscal Code (CF) (Italy) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link ItaliaCodiceFiscale.parse} or {@link ItaliaCodiceFiscale.tryParse}.
 */
export declare class ItaliaCodiceFiscale {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): ItaliaCodiceFiscale;
    /**
     * Like {@link ItaliaCodiceFiscale.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): ItaliaCodiceFiscale | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
