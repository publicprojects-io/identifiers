import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, UgandaNationalIdentificationNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["CM90123456ABCD", { valid: true }],
    ["CM90123456ABC", { valid: false, error: "Length" }],
    ["C190123456ABCD", { valid: false, error: "Structure" }],
    ["CM9012345AABCD", { valid: false, error: "Structure" }],
    ["CF85012345678X", { valid: true }],
    ["§M90123456ABCD", { valid: false, error: "Characters" }],
];

describe("@publicprojects/uganda-national-identification-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("CM90123456ABCD")).toEqual({ valid: true });
        expect(isValid("CM90123456ABCD")).toBe(true);
        const id = UgandaNationalIdentificationNumber.parse("CM90123456ABCD");
        expect(id.value).toBe(compact("CM90123456ABCD"));
        expect(id.value).toBe("CM90123456ABCD");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(UgandaNationalIdentificationNumber.tryParse("CM90123456ABCD")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(UgandaNationalIdentificationNumber.parse(compact("CM90123456ABCD")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(UgandaNationalIdentificationNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => UgandaNationalIdentificationNumber.parse(value)).toThrow(IdentifierError);
            try {
                UgandaNationalIdentificationNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(UgandaNationalIdentificationNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."CM90123456ABCD"];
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
        expect(() => validate("\ud800" + "CM90123456ABCD")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§M90123456ABCD");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => UgandaNationalIdentificationNumber.parse("§M90123456ABCD")).toThrow(IdentifierError);
        try {
            UgandaNationalIdentificationNumber.parse("§M90123456ABCD");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(UgandaNationalIdentificationNumber.tryParse("§M90123456ABCD")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => UgandaNationalIdentificationNumber.parse(undefined as unknown as string)).toThrow(/^UgandaNationalIdentificationNumber\.parse:/);
        expect(() => UgandaNationalIdentificationNumber.tryParse(undefined as unknown as string)).toThrow(/^UgandaNationalIdentificationNumber\.tryParse:/);
    });
});

describe("@publicprojects/uganda-national-identification-number-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("CM90123456ABC")).toEqual({ valid: false, error: "Length" });
        expect(validate("C190123456ABCD")).toEqual({ valid: false, error: "Structure" });
        expect(validate("CM9012345AABCD")).toEqual({ valid: false, error: "Structure" });
        expect(validate("CF85012345678X")).toEqual({ valid: true });
    });
});
