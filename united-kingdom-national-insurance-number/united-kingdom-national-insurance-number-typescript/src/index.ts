/**
 * # National Insurance Number (NINO) — United Kingdom
 *
 * Validate the National Insurance Number (NINO) of United Kingdom (National Insurance Number
 * (NINO)).
 *
 * Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
 * The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O
 * is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO,
 * CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
 *
 * **Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP,
 * payslips, form P60, tax returns, and the HMRC personal tax account.
 *
 * | | |
 * |---|---|
 * | Country | United Kingdom (United Kingdom), ISO 3166 code `GB` |
 * | Identifier | National Insurance Number (NINO) |
 * | Native name | National Insurance Number (NINO) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters
 * D, F, I, Q, U, V and the prefix-2 letter O are excluded.
 *
 * ## Validation rules
 *
 * Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
 * import { validate, UnitedKingdomNationalInsuranceNumber } from "@publicprojects/united-kingdom-national-insurance-number-with-typescript";
 *
 * validate("AB 12 34 56 C"); // { valid: true }
 * UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C").value; // "AB123456C"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate `united-kingdom-national-insurance-number`:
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
 * Thrown by {@link UnitedKingdomNationalInsuranceNumber.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C");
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
 * Validates a National Insurance Number (NINO) (United Kingdom).
 *
 * Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
 * validate("AB 12 34 56 C"); // { valid: true }
 * validate("§B 12 34 56 C"); // { valid: false, error: "Characters" }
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
 * isValid("AB 12 34 56 C"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link UnitedKingdomNationalInsuranceNumber} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("AB 12 34 56 C"); // "AB123456C"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A National Insurance Number (NINO) (United Kingdom) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link UnitedKingdomNationalInsuranceNumber.parse} and
 * {@link UnitedKingdomNationalInsuranceNumber.tryParse}, and both validate first, so holding a `UnitedKingdomNationalInsuranceNumber` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C");
 * id.value; // "AB123456C"
 * String(id); // "AB123456C"
 * JSON.stringify({ id }); // "{\"id\":\"AB123456C\"}"
 * ```
 */
export class UnitedKingdomNationalInsuranceNumber {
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
     * UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C").value; // "AB123456C"
     * ```
     */
    static parse(value: string): UnitedKingdomNationalInsuranceNumber {
        const normalized = compactUnchecked(requireString(value, "UnitedKingdomNationalInsuranceNumber.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new UnitedKingdomNationalInsuranceNumber(normalized);
    }

    /**
     * Like {@link UnitedKingdomNationalInsuranceNumber.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * UnitedKingdomNationalInsuranceNumber.tryParse("§B 12 34 56 C"); // undefined
     * ```
     */
    static tryParse(value: string): UnitedKingdomNationalInsuranceNumber | undefined {
        const normalized = compactUnchecked(requireString(value, "UnitedKingdomNationalInsuranceNumber.tryParse"));
        return validateCompact(normalized) === null ? new UnitedKingdomNationalInsuranceNumber(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof UnitedKingdomNationalInsuranceNumber && this.#value === other.#value;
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
    // Only digits and upper-case letters may appear (else Characters).
    if (!isUpperAlnum(s)) return "Characters";
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.length !== 9) return "Length";
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    const firstOk = (c: string): boolean => c >= "A" && c <= "Z" && !"DFIQUV".includes(c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    const shape =
        firstOk(s.charAt(0)) &&
        firstOk(s.charAt(1)) &&
        s.charAt(1) !== "O" &&
        isDigits(s.slice(2, 8)) &&
        s.charAt(8) >= "A" &&
        s.charAt(8) <= "D";
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].includes(s.slice(0, 2))) {
        return "Structure";
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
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

/** True when `s` is non-empty and every character is an ASCII digit or upper-case letter. */
function isUpperAlnum(s: string): boolean {
    return /^[0-9A-Z]+$/.test(s);
}
