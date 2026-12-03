import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, UnitedStatesSocialSecurityNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["123-45-6789", { valid: true }],
    ["899-99-9999", { valid: true }],
    ["000-12-3456", { valid: false, error: "Structure" }],
    ["666-12-3456", { valid: false, error: "Structure" }],
    ["900-12-3456", { valid: false, error: "Structure" }],
    ["123-00-6789", { valid: false, error: "Structure" }],
    ["123-45-0000", { valid: false, error: "Structure" }],
    ["123-45-678", { valid: false, error: "Length" }],
    ["123-45-678x", { valid: false, error: "Characters" }],
    ["000-45-6789", { valid: false, error: "Structure" }],
    ["666-45-6789", { valid: false, error: "Structure" }],
    ["900-45-6789", { valid: false, error: "Structure" }],
    ["§23-45-6789", { valid: false, error: "Characters" }],
];

describe("@publicprojects/united-states-social-security-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("123-45-6789")).toEqual({ valid: true });
        expect(isValid("123-45-6789")).toBe(true);
        const id = UnitedStatesSocialSecurityNumber.parse("123-45-6789");
        expect(id.value).toBe(compact("123-45-6789"));
        expect(id.value).toBe("123456789");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(UnitedStatesSocialSecurityNumber.tryParse("123-45-6789")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(UnitedStatesSocialSecurityNumber.parse(compact("123-45-6789")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(UnitedStatesSocialSecurityNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => UnitedStatesSocialSecurityNumber.parse(value)).toThrow(IdentifierError);
            try {
                UnitedStatesSocialSecurityNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(UnitedStatesSocialSecurityNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."123-45-6789"];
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
        expect(() => validate("\ud800" + "123-45-6789")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§23-45-6789");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => UnitedStatesSocialSecurityNumber.parse("§23-45-6789")).toThrow(IdentifierError);
        try {
            UnitedStatesSocialSecurityNumber.parse("§23-45-6789");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(UnitedStatesSocialSecurityNumber.tryParse("§23-45-6789")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => UnitedStatesSocialSecurityNumber.parse(undefined as unknown as string)).toThrow(/^UnitedStatesSocialSecurityNumber\.parse:/);
        expect(() => UnitedStatesSocialSecurityNumber.tryParse(undefined as unknown as string)).toThrow(/^UnitedStatesSocialSecurityNumber\.tryParse:/);
    });
});

describe("@publicprojects/united-states-social-security-number-with-typescript: scheme-specific cases", () => {
    test("checks excluded area group and serial", () => {
        expect(validate("123-45-6789")).toEqual({ valid: true });
        expect(validate("000-45-6789")).toEqual({ valid: false, error: "Structure" });
        expect(validate("666-45-6789")).toEqual({ valid: false, error: "Structure" });
        expect(validate("900-45-6789")).toEqual({ valid: false, error: "Structure" });
        expect(validate("123-00-6789")).toEqual({ valid: false, error: "Structure" });
        expect(validate("123-45-0000")).toEqual({ valid: false, error: "Structure" });
    });
});
