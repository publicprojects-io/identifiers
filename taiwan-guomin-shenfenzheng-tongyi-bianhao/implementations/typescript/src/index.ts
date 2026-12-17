/**
 * # National Identification Card Number — Taiwan
 *
 * Validate the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī
 * Biānhào)).
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * **Where to find it:** Printed on the National Identification Card (國民身分證) and used for National
 * Health Insurance, banking, tax filing and household registration.
 *
 * | | |
 * |---|---|
 * | Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
 * | Identifier | National Identification Card Number |
 * | Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * ## Validation rules
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
 * import { validate, TaiwanGuominShenfenzhengTongyiBianhao } from "@publicprojects/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-typescript";
 *
 * validate("A123456789"); // { valid: true }
 * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value; // "A123456789"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `taiwan-guomin-shenfenzheng-tongyi-bianhao`: same rules, same error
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
 * Thrown by {@link TaiwanGuominShenfenzhengTongyiBianhao.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789");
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
 * Validates a National Identification Card Number (Taiwan).
 *
 * A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
 * validate("A123456789"); // { valid: true }
 * validate("§123456789"); // { valid: false, error: "Characters" }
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
 * isValid("A123456789"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link TaiwanGuominShenfenzhengTongyiBianhao} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("A123456789"); // "A123456789"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A National Identification Card Number (Taiwan) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link TaiwanGuominShenfenzhengTongyiBianhao.parse} and
 * {@link TaiwanGuominShenfenzhengTongyiBianhao.tryParse}, and both validate first, so holding a `TaiwanGuominShenfenzhengTongyiBianhao` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789");
 * id.value; // "A123456789"
 * String(id); // "A123456789"
 * JSON.stringify({ id }); // "{\"id\":\"A123456789\"}"
 * ```
 */
export class TaiwanGuominShenfenzhengTongyiBianhao {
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
     * TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789").value; // "A123456789"
     * ```
     */
    static parse(value: string): TaiwanGuominShenfenzhengTongyiBianhao {
        const normalized = compactUnchecked(requireString(value, "TaiwanGuominShenfenzhengTongyiBianhao.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new TaiwanGuominShenfenzhengTongyiBianhao(normalized);
    }

    /**
     * Like {@link TaiwanGuominShenfenzhengTongyiBianhao.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * TaiwanGuominShenfenzhengTongyiBianhao.tryParse("§123456789"); // undefined
     * ```
     */
    static tryParse(value: string): TaiwanGuominShenfenzhengTongyiBianhao | undefined {
        const normalized = compactUnchecked(requireString(value, "TaiwanGuominShenfenzhengTongyiBianhao.tryParse"));
        return validateCompact(normalized) === null ? new TaiwanGuominShenfenzhengTongyiBianhao(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof TaiwanGuominShenfenzhengTongyiBianhao && this.#value === other.#value;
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
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) return "Characters";
    // One letter and nine digits: ten characters.
    if (s.length !== 10) return "Length";
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!isUpper(s.charAt(0)) || !["1", "2", "8", "9"].includes(s.charAt(1)) || !isDigits(s.slice(1))) {
        return "Structure";
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    const code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    const d = digitsOf(s.slice(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    const sum =
        Math.floor(code / 10) + (code % 10) * 9 + weightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + (d[8] ?? 0);
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 === 0 ? null : "Checksum";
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
