import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, UnitedKingdomNationalInsuranceNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["AB 12 34 56 C", { valid: true }],
    ["JG103759A", { valid: true }],
    ["DA123456C", { valid: false, error: "Structure" }],
    ["AO123456C", { valid: false, error: "Structure" }],
    ["BG123456C", { valid: false, error: "Structure" }],
    ["ZZ123456C", { valid: false, error: "Structure" }],
    ["AB123456E", { valid: false, error: "Structure" }],
    ["AB12345C", { valid: false, error: "Length" }],
    ["AB123456A", { valid: true }],
    ["§B 12 34 56 C", { valid: false, error: "Characters" }],
];

describe("@publicprojects/united-kingdom-national-insurance-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("AB 12 34 56 C")).toEqual({ valid: true });
        expect(isValid("AB 12 34 56 C")).toBe(true);
        const id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C");
        expect(id.value).toBe(compact("AB 12 34 56 C"));
        expect(id.value).toBe("AB123456C");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(UnitedKingdomNationalInsuranceNumber.tryParse("AB 12 34 56 C")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(UnitedKingdomNationalInsuranceNumber.parse(compact("AB 12 34 56 C")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(UnitedKingdomNationalInsuranceNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => UnitedKingdomNationalInsuranceNumber.parse(value)).toThrow(IdentifierError);
            try {
                UnitedKingdomNationalInsuranceNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(UnitedKingdomNationalInsuranceNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."AB 12 34 56 C"];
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
        expect(() => validate("\ud800" + "AB 12 34 56 C")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§B 12 34 56 C");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C")).toThrow(IdentifierError);
        try {
            UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(UnitedKingdomNationalInsuranceNumber.tryParse("§B 12 34 56 C")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => UnitedKingdomNationalInsuranceNumber.parse(undefined as unknown as string)).toThrow(/^UnitedKingdomNationalInsuranceNumber\.parse:/);
        expect(() => UnitedKingdomNationalInsuranceNumber.tryParse(undefined as unknown as string)).toThrow(/^UnitedKingdomNationalInsuranceNumber\.tryParse:/);
    });
});

describe("@publicprojects/united-kingdom-national-insurance-number-with-typescript: scheme-specific cases", () => {
    test("covers prose example", () => {
        expect(validate("AB123456A")).toEqual({ valid: true });
    });
});
