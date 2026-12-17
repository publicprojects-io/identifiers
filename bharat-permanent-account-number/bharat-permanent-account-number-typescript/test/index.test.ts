import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, BharatPermanentAccountNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["ABCPE1234F", { valid: true }],
    ["ABCPE1234", { valid: false, error: "Length" }],
    ["ABCPE12345", { valid: false, error: "Structure" }],
    ["ABCXE1234F", { valid: false, error: "Structure" }],
    ["ABCPE0000F", { valid: false, error: "Structure" }],
    ["ABCCE1234F", { valid: true }],
    ["§BCPE1234F", { valid: false, error: "Characters" }],
];

describe("@publicprojects/bharat-permanent-account-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("ABCPE1234F")).toEqual({ valid: true });
        expect(isValid("ABCPE1234F")).toBe(true);
        const id = BharatPermanentAccountNumber.parse("ABCPE1234F");
        expect(id.value).toBe(compact("ABCPE1234F"));
        expect(id.value).toBe("ABCPE1234F");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(BharatPermanentAccountNumber.tryParse("ABCPE1234F")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(BharatPermanentAccountNumber.parse(compact("ABCPE1234F")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(BharatPermanentAccountNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => BharatPermanentAccountNumber.parse(value)).toThrow(IdentifierError);
            try {
                BharatPermanentAccountNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(BharatPermanentAccountNumber.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."ABCPE1234F"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "ABCPE1234F")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§BCPE1234F");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => BharatPermanentAccountNumber.parse("§BCPE1234F")).toThrow(IdentifierError);
        try {
            BharatPermanentAccountNumber.parse("§BCPE1234F");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(BharatPermanentAccountNumber.tryParse("§BCPE1234F")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => BharatPermanentAccountNumber.parse(undefined as unknown as string)).toThrow(/^BharatPermanentAccountNumber\.parse:/);
        expect(() => BharatPermanentAccountNumber.tryParse(undefined as unknown as string)).toThrow(/^BharatPermanentAccountNumber\.tryParse:/);
    });
});

describe("@publicprojects/bharat-permanent-account-number-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("ABCPE1234")).toEqual({ valid: false, error: "Length" });
        expect(validate("ABCPE12345")).toEqual({ valid: false, error: "Structure" });
        expect(validate("ABCXE1234F")).toEqual({ valid: false, error: "Structure" });
        expect(validate("ABCPE0000F")).toEqual({ valid: false, error: "Structure" });
        expect(validate("ABCCE1234F")).toEqual({ valid: true });
    });
});
