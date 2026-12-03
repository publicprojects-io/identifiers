import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, HangukJuminDeungnokBeonho, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["800101-1234567", { valid: true }],
    ["000229-3000000", { valid: true }],
    ["000229-1000000", { valid: false, error: "Date" }],
    ["800101123456", { valid: false, error: "Length" }],
    ["§00101-1234567", { valid: false, error: "Characters" }],
];

describe("@publicprojects/hanguk-jumin-deungnok-beonho-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("800101-1234567")).toEqual({ valid: true });
        expect(isValid("800101-1234567")).toBe(true);
        const id = HangukJuminDeungnokBeonho.parse("800101-1234567");
        expect(id.value).toBe(compact("800101-1234567"));
        expect(id.value).toBe("8001011234567");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(HangukJuminDeungnokBeonho.tryParse("800101-1234567")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(HangukJuminDeungnokBeonho.parse(compact("800101-1234567")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(HangukJuminDeungnokBeonho.parse(value).value).toBe(compact(value));
        } else {
            expect(() => HangukJuminDeungnokBeonho.parse(value)).toThrow(IdentifierError);
            try {
                HangukJuminDeungnokBeonho.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(HangukJuminDeungnokBeonho.tryParse(value)).toBeUndefined();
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
        const example = [..."800101-1234567"];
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
        expect(() => validate("\ud800" + "800101-1234567")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§00101-1234567");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => HangukJuminDeungnokBeonho.parse("§00101-1234567")).toThrow(IdentifierError);
        try {
            HangukJuminDeungnokBeonho.parse("§00101-1234567");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(HangukJuminDeungnokBeonho.tryParse("§00101-1234567")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => HangukJuminDeungnokBeonho.parse(undefined as unknown as string)).toThrow(/^HangukJuminDeungnokBeonho\.parse:/);
        expect(() => HangukJuminDeungnokBeonho.tryParse(undefined as unknown as string)).toThrow(/^HangukJuminDeungnokBeonho\.tryParse:/);
    });
});

describe("@publicprojects/hanguk-jumin-deungnok-beonho-with-typescript: scheme-specific cases", () => {
    test("uses the century digit", () => {
        // Century digit 3 means 2000, a leap year, so 29 February exists.
        expect(validate("000229-3000000")).toEqual({ valid: true });
        // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
        expect(validate("000229-1000000")).toEqual({ valid: false, error: "Date" });
    });

    test("covers worked cases", () => {
        expect(validate("800101123456")).toEqual({ valid: false, error: "Length" });
    });
});
