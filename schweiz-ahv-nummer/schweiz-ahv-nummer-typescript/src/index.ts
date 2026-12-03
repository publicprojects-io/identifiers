/**
 * # Swiss Social Security Number (AHV/AVS Number) — Switzerland
 *
 * Validate the Swiss Social Security Number (AHV/AVS Number) of Switzerland (AHV-Nummer / Numéro
 * AVS).
 *
 * Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008. Used as the key for Switzerland's mandatory universal
 * health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.
 *
 * **Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré /
 * Versichertenkarte), the AHV/AVS card, and payslips.
 *
 * | | |
 * |---|---|
 * | Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
 * | Identifier | Swiss Social Security Number (AHV/AVS Number) |
 * | Native name | AHV-Nummer / Numéro AVS |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008.
 *
 * ## Validation rules
 *
 * Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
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
 * import { validate, SchweizAhvNummer } from "@publicprojects/schweiz-ahv-nummer-with-typescript";
 *
 * validate("756.9217.0769.85"); // { valid: true }
 * SchweizAhvNummer.parse("756.9217.0769.85").value; // "7569217076985"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `schweiz-ahv-nummer`: same rules, same
 * error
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
 * Thrown by {@link SchweizAhvNummer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     SchweizAhvNummer.parse("§56.9217.0769.85");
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
 * Validates a Swiss Social Security Number (AHV/AVS Number) (Switzerland).
 *
 * Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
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
 * validate("756.9217.0769.85"); // { valid: true }
 * validate("§56.9217.0769.85"); // { valid: false, error: "Characters" }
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
 * isValid("756.9217.0769.85"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link SchweizAhvNummer} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("756.9217.0769.85"); // "7569217076985"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Swiss Social Security Number (AHV/AVS Number) (Switzerland) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link SchweizAhvNummer.parse} and
 * {@link SchweizAhvNummer.tryParse}, and both validate first, so holding a `SchweizAhvNummer` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = SchweizAhvNummer.parse("756.9217.0769.85");
 * id.value; // "7569217076985"
 * String(id); // "7569217076985"
 * JSON.stringify({ id }); // "{\"id\":\"7569217076985\"}"
 * ```
 */
export class SchweizAhvNummer {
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
     * SchweizAhvNummer.parse("756.9217.0769.85").value; // "7569217076985"
     * ```
     */
    static parse(value: string): SchweizAhvNummer {
        const normalized = compactUnchecked(requireString(value, "SchweizAhvNummer.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new SchweizAhvNummer(normalized);
    }

    /**
     * Like {@link SchweizAhvNummer.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * SchweizAhvNummer.tryParse("§56.9217.0769.85"); // undefined
     * ```
     */
    static tryParse(value: string): SchweizAhvNummer | undefined {
        const normalized = compactUnchecked(requireString(value, "SchweizAhvNummer.tryParse"));
        return validateCompact(normalized) === null ? new SchweizAhvNummer(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof SchweizAhvNummer && this.#value === other.#value;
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
    // Only digits (else Characters), exactly thirteen (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!s.startsWith("756")) return "Structure";
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    const d = digitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    let sum = 0;
    d.slice(0, 12).forEach((n, i) => {
        sum += n * (i % 2 === 0 ? 1 : 3);
    });
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - (sum % 10)) % 10 === d[12] ? null : "Checksum";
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

/**
 * Every character a digit (else `"Characters"`), and one of the allowed lengths (else
 * `"Length"`); `null` when both hold.
 */
function checkDigits(s: string, lengths: readonly number[]): ErrorKind | null {
    if (!isDigits(s)) return "Characters";
    if (!lengths.includes(s.length)) return "Length";
    return null;
}

/** The value of each character of an all-digit string. */
function digitsOf(s: string): number[] {
    return Array.from(s, (c) => c.charCodeAt(0) - 48);
}
