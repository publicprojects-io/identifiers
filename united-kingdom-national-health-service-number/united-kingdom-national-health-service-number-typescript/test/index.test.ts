import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, UnitedKingdomNationalHealthServiceNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["943 476 5919", { valid: true }],
    ["9434765919", { valid: true }],
    ["943 476 5900", { valid: true }],
    ["999 999 9999", { valid: true }],
    ["943 476 5918", { valid: false, error: "Checksum" }],
    ["943 476 5960", { valid: false, error: "Checksum" }],
    ["943 476 591", { valid: false, error: "Length" }],
    ["943 476 59190", { valid: false, error: "Length" }],
    ["943 476 591X", { valid: false, error: "Characters" }],
    ["", { valid: false, error: "Characters" }],
    ["9434765080", { valid: true }],
    ["9434765030", { valid: false, error: "Checksum" }],
    ["9434765918", { valid: false, error: "Checksum" }],
    ["§43 476 5919", { valid: false, error: "Characters" }],
];

describe("@publicprojects/united-kingdom-national-health-service-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("943 476 5919")).toEqual({ valid: true });
        expect(isValid("943 476 5919")).toBe(true);
        const id = UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919");
        expect(id.value).toBe(compact("943 476 5919"));
        expect(id.value).toBe("9434765919");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(UnitedKingdomNationalHealthServiceNumber.tryParse("943 476 5919")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(UnitedKingdomNationalHealthServiceNumber.parse(compact("943 476 5919")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(UnitedKingdomNationalHealthServiceNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => UnitedKingdomNationalHealthServiceNumber.parse(value)).toThrow(IdentifierError);
            try {
                UnitedKingdomNationalHealthServiceNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(UnitedKingdomNationalHealthServiceNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."943 476 5919"];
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
        expect(() => validate("\ud800" + "943 476 5919")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§43 476 5919");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => UnitedKingdomNationalHealthServiceNumber.parse("§43 476 5919")).toThrow(IdentifierError);
        try {
            UnitedKingdomNationalHealthServiceNumber.parse("§43 476 5919");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(UnitedKingdomNationalHealthServiceNumber.tryParse("§43 476 5919")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => UnitedKingdomNationalHealthServiceNumber.parse(undefined as unknown as string)).toThrow(/^UnitedKingdomNationalHealthServiceNumber\.parse:/);
        expect(() => UnitedKingdomNationalHealthServiceNumber.tryParse(undefined as unknown as string)).toThrow(/^UnitedKingdomNationalHealthServiceNumber\.tryParse:/);
    });
});

describe("@publicprojects/united-kingdom-national-health-service-number-with-typescript: scheme-specific cases", () => {
    test("checks modulus11 and unissued ten", () => {
        expect(validate("9434765080")).toEqual({ valid: true });
        expect(validate("9434765030")).toEqual({ valid: false, error: "Checksum" });
        expect(validate("9434765918")).toEqual({ valid: false, error: "Checksum" });
    });
});
