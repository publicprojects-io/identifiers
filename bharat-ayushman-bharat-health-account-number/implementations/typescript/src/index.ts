/**
 * # Ayushman Bharat Health Account (ABHA) Number — India
 *
 * Validate the Ayushman Bharat Health Account (ABHA) Number of India (आयुष्मान भारत स्वास्थ्य खाता
 * संख्या (ABHA Number)).
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the
 * Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and
 * digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.
 *
 * **Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked
 * for at hospital and clinic registration.
 *
 * | | |
 * |---|---|
 * | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
 * | Identifier | Ayushman Bharat Health Account (ABHA) Number |
 * | Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the
 * Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and
 * digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.
 *
 * ## Validation rules
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number
 * issued by the National Health Authority. No check-digit algorithm is published, so only the
 * length and the digits are checked. Not the ABHA address (name@abdm).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```ts
 * import { validate, BharatAyushmanBharatHealthAccountNumber } from "@publicprojects/bharat-ayushman-bharat-health-account-number-with-typescript";
 *
 * validate("12-3456-7890-1234"); // { valid: true }
 * BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234").value; // "12345678901234"
 * ```
 *
 * This package is the TypeScript twin of the Rust crate
 * `bharat-ayushman-bharat-health-account-number`: same rules, same error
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
 * - `"Structure"`: never reported by this identifier.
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
 * Thrown by {@link BharatAyushmanBharatHealthAccountNumber.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {
 *     BharatAyushmanBharatHealthAccountNumber.parse("§2-3456-7890-1234");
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
 * Validates a Ayushman Bharat Health Account (ABHA) Number (India).
 *
 * Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number
 * issued by the National Health Authority. No check-digit algorithm is published, so only the
 * length and the digits are checked. Not the ABHA address (name@abdm).
 *
 * The value is first reduced to its {@link compact} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{ valid: true }`, or `{ valid: false, error }` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("12-3456-7890-1234"); // { valid: true }
 * validate("§2-3456-7890-1234"); // { valid: false, error: "Characters" }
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
 * isValid("12-3456-7890-1234"); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * {@link validate} calls this first, and {@link BharatAyushmanBharatHealthAccountNumber} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("12-3456-7890-1234"); // "12345678901234"
 * ```
 */
export function compact(value: string): string {
    return compactUnchecked(requireString(value, "compact"));
}

/**
 * A Ayushman Bharat Health Account (ABHA) Number (India) that has passed {@link validate}, held in its
 * {@link compact} form.
 *
 * The constructor is private: the only ways to make one are {@link BharatAyushmanBharatHealthAccountNumber.parse} and
 * {@link BharatAyushmanBharatHealthAccountNumber.tryParse}, and both validate first, so holding a `BharatAyushmanBharatHealthAccountNumber` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234");
 * id.value; // "12345678901234"
 * String(id); // "12345678901234"
 * JSON.stringify({ id }); // "{\"id\":\"12345678901234\"}"
 * ```
 */
export class BharatAyushmanBharatHealthAccountNumber {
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
     * BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234").value; // "12345678901234"
     * ```
     */
    static parse(value: string): BharatAyushmanBharatHealthAccountNumber {
        const normalized = compactUnchecked(requireString(value, "BharatAyushmanBharatHealthAccountNumber.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new BharatAyushmanBharatHealthAccountNumber(normalized);
    }

    /**
     * Like {@link BharatAyushmanBharatHealthAccountNumber.parse}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * BharatAyushmanBharatHealthAccountNumber.tryParse("§2-3456-7890-1234"); // undefined
     * ```
     */
    static tryParse(value: string): BharatAyushmanBharatHealthAccountNumber | undefined {
        const normalized = compactUnchecked(requireString(value, "BharatAyushmanBharatHealthAccountNumber.tryParse"));
        return validateCompact(normalized) === null ? new BharatAyushmanBharatHealthAccountNumber(normalized) : undefined;
    }

    /** The identifier in its {@link compact} form. */
    get value(): string {
        return this.#value;
    }

    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean {
        return other instanceof BharatAyushmanBharatHealthAccountNumber && this.#value === other.#value;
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
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, [14]);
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
