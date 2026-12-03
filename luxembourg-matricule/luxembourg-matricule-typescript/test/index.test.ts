import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, LuxembourgMatricule, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1893 1201 05732", { valid: true }],
    ["1893120105742", { valid: false, error: "Checksum" }],
    ["1893120105733", { valid: false, error: "Checksum" }],
    ["1893130105732", { valid: false, error: "Date" }],
    ["189312010573", { valid: false, error: "Length" }],
    ["§893 1201 05732", { valid: false, error: "Characters" }],
];

describe("@publicprojects/luxembourg-matricule-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1893 1201 05732")).toEqual({ valid: true });
        expect(isValid("1893 1201 05732")).toBe(true);
        const id = LuxembourgMatricule.parse("1893 1201 05732");
        expect(id.value).toBe(compact("1893 1201 05732"));
        expect(id.value).toBe("1893120105732");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(LuxembourgMatricule.tryParse("1893 1201 05732")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(LuxembourgMatricule.parse(compact("1893 1201 05732")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(LuxembourgMatricule.parse(value).value).toBe(compact(value));
        } else {
            expect(() => LuxembourgMatricule.parse(value)).toThrow(IdentifierError);
            try {
                LuxembourgMatricule.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(LuxembourgMatricule.tryParse(value)).toBeUndefined();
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
        const example = [..."1893 1201 05732"];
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
        expect(() => validate("\ud800" + "1893 1201 05732")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§893 1201 05732");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => LuxembourgMatricule.parse("§893 1201 05732")).toThrow(IdentifierError);
        try {
            LuxembourgMatricule.parse("§893 1201 05732");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(LuxembourgMatricule.tryParse("§893 1201 05732")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => LuxembourgMatricule.parse(undefined as unknown as string)).toThrow(/^LuxembourgMatricule\.parse:/);
        expect(() => LuxembourgMatricule.tryParse(undefined as unknown as string)).toThrow(/^LuxembourgMatricule\.tryParse:/);
    });
});

describe("@publicprojects/luxembourg-matricule-with-typescript: scheme-specific cases", () => {
    test("rejects each check digit", () => {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        expect(validate("1893120105742")).toEqual({ valid: false, error: "Checksum" });
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        expect(validate("1893120105733")).toEqual({ valid: false, error: "Checksum" });
        // Month 13 does not exist, so the date rule fires before either check digit.
        expect(validate("1893130105732")).toEqual({ valid: false, error: "Date" });
    });

    test("covers worked cases", () => {
        expect(validate("189312010573")).toEqual({ valid: false, error: "Length" });
    });
});
