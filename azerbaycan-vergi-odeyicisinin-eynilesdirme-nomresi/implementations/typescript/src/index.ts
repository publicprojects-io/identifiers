/**
 * # Taxpayer Identification Number (VOEN) — Azerbaijan
 *
 * Validate the Taxpayer Identification Number (VOEN) of Azerbaijan (Vergi ödəyicisinin eyniləşdirmə
 * nömrəsi (VÖEN)).
 *
 * Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit
 * serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal
 * person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN
 * instead.
 *
 * **Where to find it:** Printed on the taxpayer registration certificate and on invoices, and
 * searchable in the State Tax Service taxpayer register.
 *
 * | | |
 * |---|---|
 * | Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
 * | Identifier | Taxpayer Identification Number (VOEN) |
 * | Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit
 * serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal
 * person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN
 * instead.
 *
 * ## Validation rules
 *
 * Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a
 * six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for
 * a legal person and 2 for a natural person.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, AzerbaycanVergiOdeyicisininEynilesdirmeNomresi } from "@publicprojects/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-typescript";
 *
 * validate("1400057421"); // { valid: true }
 * AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("1400057421").value; // "1400057421"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`: same rules, same error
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
 * - `"Checksum"`: never reported by this identifier.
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
 * Thrown by {@link AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("§400057421");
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
 * Validates a Taxpayer Identification Number (VOEN) (Azerbaijan).
 *
 * Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a
 * six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for
 * a legal person and 2 for a natural person.
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("1400057421"); // { valid: true }
 * validate("§400057421"); // { valid: false, error: "Characters" }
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
 * isValid("1400057421"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link AzerbaycanVergiOdeyicisininEynilesdirmeNomresi} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("1400057421"); // "1400057421"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Taxpayer Identification Number (VOEN) (Azerbaijan) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse} and
 * {@link AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.tryParse}, and both validate first, so holding a `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("1400057421");
 * id.value; // "1400057421"
 * String(id); // "1400057421"
 * JSON.stringify({ id }); // "{\"id\":\"1400057421\"}"
 * ```
 */
export class AzerbaycanVergiOdeyicisininEynilesdirmeNomresi {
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
     * AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse("1400057421").value; // "1400057421"
     * ```
     */
    static parse(value: string): AzerbaycanVergiOdeyicisininEynilesdirmeNomresi {
        const normalized = compactUnchecked(requireString(value, "AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new AzerbaycanVergiOdeyicisininEynilesdirmeNomresi(normalized);
    }

    /**
     * Like {@link AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.tryParse("§400057421"); // undefined
     * ```
     */
    static tryParse(value: string): AzerbaycanVergiOdeyicisininEynilesdirmeNomresi | undefined {
        const normalized = compactUnchecked(requireString(value, "AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.tryParse"));
        return validateCompact(normalized) === null ? new AzerbaycanVergiOdeyicisininEynilesdirmeNomresi(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof AzerbaycanVergiOdeyicisininEynilesdirmeNomresi && this.#value === other.#value;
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
    // A VOEN is ten digits.
    const e = checkDigits(s, [10]);
    if (e) return e;
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return s[9] === "1" || s[9] === "2" ? null : "Structure";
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
