/**
 * # French Social Security Number (NIR) — France
 *
 * Validate the French Social Security Number (NIR) of France (Numéro d'Identification au Répertoire
 * (NIR)).
 *
 * Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * **Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health
 * portal, France Connect, and pension correspondence.
 *
 * | | |
 * |---|---|
 * | Country | France (France), ISO 3166 code `FR` |
 * | Identifier | French Social Security Number (NIR) |
 * | Native name | Numéro d'Identification au Répertoire (NIR) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month,
 * department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check
 * key.
 *
 * ## Validation rules
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * import { validate, FranceNumeroDIdentificationAuRepertoire } from "@publicprojects/france-numero-d-identification-au-repertoire-with-typescript";
 *
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value; // "255081416802538"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `france-numero-d-identification-au-repertoire`: same rules, same error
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
 * Thrown by {@link FranceNumeroDIdentificationAuRepertoire.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     FranceNumeroDIdentificationAuRepertoire.parse("§ 55 08 14 168 025 38");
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
 * Validates a French Social Security Number (NIR) (France).
 *
 * Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * validate("2 55 08 14 168 025 38"); // { valid: true }
 * validate("§ 55 08 14 168 025 38"); // { valid: false, error: "Characters" }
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
 * isValid("2 55 08 14 168 025 38"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing else is touched.
 *
 * {@link validate} calls this first, and {@link FranceNumeroDIdentificationAuRepertoire} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("2 55 08 14 168 025 38"); // "255081416802538"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A French Social Security Number (NIR) (France) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link FranceNumeroDIdentificationAuRepertoire.parse} and
 * {@link FranceNumeroDIdentificationAuRepertoire.tryParse}, and both validate first, so holding a `FranceNumeroDIdentificationAuRepertoire` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38");
 * id.value; // "255081416802538"
 * String(id); // "255081416802538"
 * JSON.stringify({ id }); // "{\"id\":\"255081416802538\"}"
 * ```
 */
export class FranceNumeroDIdentificationAuRepertoire {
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
     * FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38").value; // "255081416802538"
     * ```
     */
    static parse(value: string): FranceNumeroDIdentificationAuRepertoire {
        const normalized = compactUnchecked(requireString(value, "FranceNumeroDIdentificationAuRepertoire.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new FranceNumeroDIdentificationAuRepertoire(normalized);
    }

    /**
     * Like {@link FranceNumeroDIdentificationAuRepertoire.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * FranceNumeroDIdentificationAuRepertoire.tryParse("§ 55 08 14 168 025 38"); // undefined
     * ```
     */
    static tryParse(value: string): FranceNumeroDIdentificationAuRepertoire | undefined {
        const normalized = compactUnchecked(requireString(value, "FranceNumeroDIdentificationAuRepertoire.tryParse"));
        return validateCompact(normalized) === null ? new FranceNumeroDIdentificationAuRepertoire(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof FranceNumeroDIdentificationAuRepertoire && this.#value === other.#value;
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
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (!/^[0-9AB]+$/.test(s)) return "Characters";
    // Thirteen-character body plus a two-digit key.
    if (s.length !== 15) return "Length";
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    const department = s.slice(5, 7);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        !isDigits(s.slice(0, 5)) ||
        !(isDigits(department) || department === "2A" || department === "2B") ||
        !isDigits(s.slice(7))
    ) {
        return "Structure";
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    const body = s.slice(0, 13).replaceAll("2A", "19").replaceAll("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - modulo(body, 97) === number(s.slice(13)) ? null : "Checksum";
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

/** The decimal value of an all-digit string (callers keep it under 16 digits); large input saturates at 2^64. */
function number(s: string): number {
    let n = 0;
    for (let i = 0; i < s.length; i++) n = Math.min(n * 10 + (s.charCodeAt(i) - 48), 2 ** 64);
    return n;
}

/** `digits` (an all-digit string) modulo `n`, digit by digit, so a long number stays exact. */
function modulo(digits: string, n: number): number {
    let r = 0;
    for (let i = 0; i < digits.length; i++) r = (r * 10 + (digits.charCodeAt(i) - 48)) % n;
    return r;
}
