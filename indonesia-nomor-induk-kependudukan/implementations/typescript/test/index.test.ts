import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, IndonesiaNomorIndukKependudukan, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["3171 0145 0180 0001", { valid: true }],
    ["3171010110800001", { valid: true }],
    ["3171015110800001", { valid: true }],
    ["3171013110800001", { valid: true }],
    ["3171011113800001", { valid: false, error: "Date" }],
    ["317101011080000", { valid: false, error: "Length" }],
    ["0071014501800001", { valid: false, error: "Structure" }],
    ["§171 0145 0180 0001", { valid: false, error: "Characters" }],
];

describe("@publicprojects/indonesia-nomor-induk-kependudukan-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("3171 0145 0180 0001")).toEqual({ valid: true });
        expect(isValid("3171 0145 0180 0001")).toBe(true);
        const id = IndonesiaNomorIndukKependudukan.parse("3171 0145 0180 0001");
        expect(id.value).toBe(compact("3171 0145 0180 0001"));
        expect(id.value).toBe("3171014501800001");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(IndonesiaNomorIndukKependudukan.tryParse("3171 0145 0180 0001")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(IndonesiaNomorIndukKependudukan.parse(compact("3171 0145 0180 0001")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(IndonesiaNomorIndukKependudukan.parse(value).value).toBe(compact(value));
        } else {
            expect(() => IndonesiaNomorIndukKependudukan.parse(value)).toThrow(IdentifierError);
            try {
                IndonesiaNomorIndukKependudukan.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(IndonesiaNomorIndukKependudukan.tryParse(value)).toBeUndefined();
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
        const example = [..."3171 0145 0180 0001"];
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
        expect(() => validate("\ud800" + "3171 0145 0180 0001")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§171 0145 0180 0001");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => IndonesiaNomorIndukKependudukan.parse("§171 0145 0180 0001")).toThrow(IdentifierError);
        try {
            IndonesiaNomorIndukKependudukan.parse("§171 0145 0180 0001");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(IndonesiaNomorIndukKependudukan.tryParse("§171 0145 0180 0001")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => IndonesiaNomorIndukKependudukan.parse(undefined as unknown as string)).toThrow(/^IndonesiaNomorIndukKependudukan\.parse:/);
        expect(() => IndonesiaNomorIndukKependudukan.tryParse(undefined as unknown as string)).toThrow(/^IndonesiaNomorIndukKependudukan\.tryParse:/);
    });
});

describe("@publicprojects/indonesia-nomor-induk-kependudukan-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("0071014501800001")).toEqual({ valid: false, error: "Structure" });
    });
});
