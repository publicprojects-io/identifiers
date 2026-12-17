/**
 * # National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) — Singapore
 *
 * Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number
 * (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification
 * Number (FIN)).
 *
 * One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
 * foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
 * letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
 * products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping
 * (10 - remainder) through a lookup table to a letter.
 *
 * **Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series
 * NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life
 * national health schemes.
 *
 * | | |
 * |---|---|
 * | Country | Singapore (Singapore), ISO 3166 code `SG` |
 * | Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M
 * for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by
 * multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for
 * a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder)
 * through a lookup table to a letter.
 *
 * ## Validation rules
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
 * ```ts
 * import { validate, SingaporeNationalRegistrationIdentityCard } from "@publicprojects/singapore-national-registration-identity-card-with-typescript";
 *
 * validate("S1234567D"); // { valid: true }
 * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value; // "S1234567D"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `singapore-national-registration-identity-card`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
 * - `"Characters"`: reported for a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: reported for too few or too many characters once separators are removed.
 * - `"Checksum"`: reported for the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 * - `"Date"`: never reported by this identifier.
 * - `"Structure"`: reported for a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```ts
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 */
export const ERROR_MESSAGES: Readonly<Record<ErrorKind, string>> = Object.freeze({
    Characters: "characters that cannot appear in this identifier",
    Length: "the wrong number of characters",
    Checksum: "the check digit or check letter does not match",
    Date: "an embedded date that is not a real calendar date",
    Structure: "a structural rule of the scheme is broken",
});

/**
 * The result of {@link validate}: valid, or invalid with the first rule broken.
 */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * Thrown by {@link SingaporeNationalRegistrationIdentityCard.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     SingaporeNationalRegistrationIdentityCard.parse("§1234567D");
 * } catch (error) {
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }
 * ```
 */
export class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;

    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind) {
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        this.kind = kind;
    }
}

/** The one valid result, shared because it carries no data. */
const VALID: ValidationResult = Object.freeze({ valid: true });

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @throws TypeError when `value` is not a string.
 */
function requireString(value: unknown, name: string): string {
    if (typeof value !== "string") {
        throw new TypeError(`${name}: expected a string, got ${typeof value}`);
    }
    return value;
}

/**
 * Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore).
 *
 * A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
 * digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in
 * JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("S1234567D"); // { valid: true }
 * validate("§1234567D"); // { valid: false, error: "Characters" }
 * ```
 */
export function validate(value: string): ValidationResult {
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({ valid: false, error });
}

/**
 * True when {@link validate} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {@link validate} when the reason matters.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * isValid("S1234567D"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link SingaporeNationalRegistrationIdentityCard} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("S1234567D"); // "S1234567D"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link SingaporeNationalRegistrationIdentityCard.parse} and
 * {@link SingaporeNationalRegistrationIdentityCard.tryParse}, and both validate first, so holding a `SingaporeNationalRegistrationIdentityCard` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D");
 * id.value; // "S1234567D"
 * String(id); // "S1234567D"
 * JSON.stringify({ id }); // "{\"id\":\"S1234567D\"}"
 * ```
 */
export class SingaporeNationalRegistrationIdentityCard {
    readonly #value: string;

    private constructor(value: string) {
        this.#value = value;
    }

    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @param value - The identifier as typed or stored.
     * @returns The validated identifier.
     * @throws {@link IdentifierError} naming the first rule broken; see {@link validate}.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * SingaporeNationalRegistrationIdentityCard.parse("S1234567D").value; // "S1234567D"
     * ```
     */
    static parse(value: string): SingaporeNationalRegistrationIdentityCard {
        const normalized = compactUnchecked(requireString(value, "SingaporeNationalRegistrationIdentityCard.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new SingaporeNationalRegistrationIdentityCard(normalized);
    }

    /**
     * Like {@link SingaporeNationalRegistrationIdentityCard.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * SingaporeNationalRegistrationIdentityCard.tryParse("§1234567D"); // undefined
     * ```
     */
    static tryParse(value: string): SingaporeNationalRegistrationIdentityCard | undefined {
        const normalized = compactUnchecked(requireString(value, "SingaporeNationalRegistrationIdentityCard.tryParse"));
        return validateCompact(normalized) === null ? new SingaporeNationalRegistrationIdentityCard(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof SingaporeNationalRegistrationIdentityCard && this.#value === other.#value;
    }

    /** The {@link compact} form, without separators. */
    toString(): string {
        return this.#value;
    }

    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string {
        return this.#value;
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

function validateCompact(s: string): ErrorKind | null {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length !== 9) return "Length";
    const first = s.charAt(0);
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!["S", "T", "F", "G"].includes(first) || !isDigits(s.slice(1, 8)) || !isUpper(s.charAt(8))) {
        return "Structure";
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    const offset = first === "T" || first === "G" ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    const sum = weightedSum(digitsOf(s.slice(1, 8)), [2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const table = first === "S" || first === "T" ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table.charAt(sum % 11) === s.charAt(8) ? null : "Checksum";
}

/** Separators removed; see the exported `compact`. */
function compactUnchecked(value: string): string {
    return stripSeparators(value);
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
function stripSeparators(value: string): string {
    return value.replace(/[ .\-/]/g, "");
}

/** True when `s` is non-empty and every character is an ASCII digit. */
function isDigits(s: string): boolean {
    return /^[0-9]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII upper-case letter. */
function isUpper(s: string): boolean {
    return /^[A-Z]+$/.test(s);
}

/** True when `s` is non-empty and every character is an ASCII digit or upper-case letter. */
function isUpperAlnum(s: string): boolean {
    return /^[0-9A-Z]+$/.test(s);
}

/** The value of each character of an all-digit string. */
function digitsOf(s: string): number[] {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
}

/** The sum of each digit times its weight, over as many digits as both lists have. */
function weightedSum(digits: readonly number[], weights: readonly number[]): number {
    let sum = 0;
    const n = Math.min(digits.length, weights.length);
    for (let i = 0; i < n; i++) sum += (digits[i] as number) * (weights[i] as number);
    return sum;
}
