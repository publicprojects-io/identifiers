import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, PilipinasPhilsysCardNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1234-5678-9012-3456", { valid: true }],
    ["123456789012", { valid: false, error: "Length" }],
    ["§234-5678-9012-3456", { valid: false, error: "Characters" }],
];

describe("@publicprojects/pilipinas-philsys-card-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1234-5678-9012-3456")).toEqual({ valid: true });
        expect(isValid("1234-5678-9012-3456")).toBe(true);
        const id = PilipinasPhilsysCardNumber.parse("1234-5678-9012-3456");
        expect(id.value).toBe(compact("1234-5678-9012-3456"));
        expect(id.value).toBe("1234567890123456");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(PilipinasPhilsysCardNumber.tryParse("1234-5678-9012-3456")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(PilipinasPhilsysCardNumber.parse(compact("1234-5678-9012-3456")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(PilipinasPhilsysCardNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => PilipinasPhilsysCardNumber.parse(value)).toThrow(IdentifierError);
            try {
                PilipinasPhilsysCardNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(PilipinasPhilsysCardNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."1234-5678-9012-3456"];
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
        expect(() => validate("\ud800" + "1234-5678-9012-3456")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§234-5678-9012-3456");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => PilipinasPhilsysCardNumber.parse("§234-5678-9012-3456")).toThrow(IdentifierError);
        try {
            PilipinasPhilsysCardNumber.parse("§234-5678-9012-3456");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(PilipinasPhilsysCardNumber.tryParse("§234-5678-9012-3456")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => PilipinasPhilsysCardNumber.parse(undefined as unknown as string)).toThrow(/^PilipinasPhilsysCardNumber\.parse:/);
        expect(() => PilipinasPhilsysCardNumber.tryParse(undefined as unknown as string)).toThrow(/^PilipinasPhilsysCardNumber\.tryParse:/);
    });
});

describe("@publicprojects/pilipinas-philsys-card-number-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("123456789012")).toEqual({ valid: false, error: "Length" });
    });
});
