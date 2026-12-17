import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SouthAfricaIdentityNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["8001015009087", { valid: true }],
    ["8001015009086", { valid: false, error: "Checksum" }],
    ["8013015009087", { valid: false, error: "Date" }],
    ["800101500908", { valid: false, error: "Length" }],
    ["800101500908x", { valid: false, error: "Characters" }],
    ["8001015009287", { valid: false, error: "Structure" }],
    ["§001015009087", { valid: false, error: "Characters" }],
];

describe("@publicprojects/south-africa-identity-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("8001015009087")).toEqual({ valid: true });
        expect(isValid("8001015009087")).toBe(true);
        const id = SouthAfricaIdentityNumber.parse("8001015009087");
        expect(id.value).toBe(compact("8001015009087"));
        expect(id.value).toBe("8001015009087");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SouthAfricaIdentityNumber.tryParse("8001015009087")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SouthAfricaIdentityNumber.parse(compact("8001015009087")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SouthAfricaIdentityNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SouthAfricaIdentityNumber.parse(value)).toThrow(IdentifierError);
            try {
                SouthAfricaIdentityNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SouthAfricaIdentityNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."8001015009087"];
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
        expect(() => validate("\ud800" + "8001015009087")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§001015009087");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SouthAfricaIdentityNumber.parse("§001015009087")).toThrow(IdentifierError);
        try {
            SouthAfricaIdentityNumber.parse("§001015009087");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SouthAfricaIdentityNumber.tryParse("§001015009087")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SouthAfricaIdentityNumber.parse(undefined as unknown as string)).toThrow(/^SouthAfricaIdentityNumber\.parse:/);
        expect(() => SouthAfricaIdentityNumber.tryParse(undefined as unknown as string)).toThrow(/^SouthAfricaIdentityNumber\.tryParse:/);
    });
});

describe("@publicprojects/south-africa-identity-number-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("8001015009287")).toEqual({ valid: false, error: "Structure" });
    });
});
