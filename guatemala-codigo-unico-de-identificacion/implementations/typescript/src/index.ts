/**
 * # Unique Identification Code (CUI) — Guatemala
 *
 * Validate the Unique Identification Code (CUI) of Guatemala (Código Único de Identificación
 * (CUI)).
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * **Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI)
 * issued by RENAP, and given at birth registration.
 *
 * | | |
 * |---|---|
 * | Country | Guatemala (Guatemala), ISO 3166 code `GT` |
 * | Identifier | Unique Identification Code (CUI) |
 * | Native name | Código Único de Identificación (CUI) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then
 * two for the department and two for the municipality of birth (RENAP). RENAP does not publish the
 * check-digit formula; open-source validators use weights 2 to 9 over the first eight digits,
 * modulo 11, but that is not confirmed by the registry.
 *
 * ## Validation rules
 *
 * Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and
 * a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
 * department and the municipality are checked, not the check digit.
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
 * import { validate, GuatemalaCodigoUnicoDeIdentificacion } from "@publicprojects/guatemala-codigo-unico-de-identificacion-with-typescript";
 *
 * validate("2643 13860 0101"); // { valid: true }
 * GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101").value; // "2643138600101"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `guatemala-codigo-unico-de-identificacion`:
 * same rules, same error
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
 * Thrown by {@link GuatemalaCodigoUnicoDeIdentificacion.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     GuatemalaCodigoUnicoDeIdentificacion.parse("§643 13860 0101");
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
 * Validates a Unique Identification Code (CUI) (Guatemala).
 *
 * Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and
 * a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
 * department and the municipality are checked, not the check digit.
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
 * validate("2643 13860 0101"); // { valid: true }
 * validate("§643 13860 0101"); // { valid: false, error: "Characters" }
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
 * isValid("2643 13860 0101"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link GuatemalaCodigoUnicoDeIdentificacion} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("2643 13860 0101"); // "2643138600101"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Unique Identification Code (CUI) (Guatemala) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link GuatemalaCodigoUnicoDeIdentificacion.parse} and
 * {@link GuatemalaCodigoUnicoDeIdentificacion.tryParse}, and both validate first, so holding a `GuatemalaCodigoUnicoDeIdentificacion` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101");
 * id.value; // "2643138600101"
 * String(id); // "2643138600101"
 * JSON.stringify({ id }); // "{\"id\":\"2643138600101\"}"
 * ```
 */
export class GuatemalaCodigoUnicoDeIdentificacion {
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
     * GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101").value; // "2643138600101"
     * ```
     */
    static parse(value: string): GuatemalaCodigoUnicoDeIdentificacion {
        const normalized = compactUnchecked(requireString(value, "GuatemalaCodigoUnicoDeIdentificacion.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new GuatemalaCodigoUnicoDeIdentificacion(normalized);
    }

    /**
     * Like {@link GuatemalaCodigoUnicoDeIdentificacion.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * GuatemalaCodigoUnicoDeIdentificacion.tryParse("§643 13860 0101"); // undefined
     * ```
     */
    static tryParse(value: string): GuatemalaCodigoUnicoDeIdentificacion | undefined {
        const normalized = compactUnchecked(requireString(value, "GuatemalaCodigoUnicoDeIdentificacion.tryParse"));
        return validateCompact(normalized) === null ? new GuatemalaCodigoUnicoDeIdentificacion(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof GuatemalaCodigoUnicoDeIdentificacion && this.#value === other.#value;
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
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    const e = checkDigits(s, [13]);
    if (e) return e;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    const department = field(s.slice(9, 11));
    const municipality = field(s.slice(11, 13));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    const count = department >= 1 ? MUNICIPALITIES[department - 1] : undefined;
    if (count === undefined) return "Structure";
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : "Structure";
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

/** The decimal value of an all-digit string (callers keep it under 16 digits); large input saturates at 2^64. */
function number(s: string): number {
    let n = 0;
    for (let i = 0; i < s.length; i++) n = Math.min(n * 10 + (s.charCodeAt(i) - 48), 2 ** 64);
    return n;
}

/** The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1. */
function field(s: string): number {
    return Math.min(number(s), 4294967295);
}
