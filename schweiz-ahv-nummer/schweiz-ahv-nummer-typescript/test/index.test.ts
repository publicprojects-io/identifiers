import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SchweizAhvNummer, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["756.9217.0769.85", { valid: true }],
    ["756.9217.0769.84", { valid: false, error: "Checksum" }],
    ["757.9217.0769.85", { valid: false, error: "Structure" }],
    ["756.9217.0769.8", { valid: false, error: "Length" }],
    ["756.9217.0769.8x", { valid: false, error: "Characters" }],
    ["756.9217.0706.00", { valid: true }],
    ["755.9217.0769.85", { valid: false, error: "Structure" }],
    ["§56.9217.0769.85", { valid: false, error: "Characters" }],
];

describe("@publicprojects/schweiz-ahv-nummer-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("756.9217.0769.85")).toEqual({ valid: true });
        expect(isValid("756.9217.0769.85")).toBe(true);
        const id = SchweizAhvNummer.parse("756.9217.0769.85");
        expect(id.value).toBe(compact("756.9217.0769.85"));
        expect(id.value).toBe("7569217076985");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SchweizAhvNummer.tryParse("756.9217.0769.85")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SchweizAhvNummer.parse(compact("756.9217.0769.85")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SchweizAhvNummer.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SchweizAhvNummer.parse(value)).toThrow(IdentifierError);
            try {
                SchweizAhvNummer.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SchweizAhvNummer.tryParse(value)).toBeUndefined();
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
        const example = [..."756.9217.0769.85"];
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
        expect(() => validate("\ud800" + "756.9217.0769.85")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§56.9217.0769.85");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SchweizAhvNummer.parse("§56.9217.0769.85")).toThrow(IdentifierError);
        try {
            SchweizAhvNummer.parse("§56.9217.0769.85");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SchweizAhvNummer.tryParse("§56.9217.0769.85")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SchweizAhvNummer.parse(undefined as unknown as string)).toThrow(/^SchweizAhvNummer\.parse:/);
        expect(() => SchweizAhvNummer.tryParse(undefined as unknown as string)).toThrow(/^SchweizAhvNummer\.tryParse:/);
    });
});

describe("@publicprojects/schweiz-ahv-nummer-with-typescript: scheme-specific cases", () => {
    test("checks country prefix and ean13", () => {
        expect(validate("756.9217.0706.00")).toEqual({ valid: true });
        expect(validate("755.9217.0769.85")).toEqual({ valid: false, error: "Structure" });
        expect(validate("756.9217.0769.84")).toEqual({ valid: false, error: "Checksum" });
    });
});
