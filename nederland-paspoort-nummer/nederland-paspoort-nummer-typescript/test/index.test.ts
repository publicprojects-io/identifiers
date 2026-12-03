import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, NederlandPaspoortNummer, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["SPECI2014", { valid: true }],
    ["SPOCI2014", { valid: false, error: "Structure" }],
    ["S1ECI2014", { valid: false, error: "Structure" }],
    ["SPECI201X", { valid: false, error: "Structure" }],
    ["SPECI201", { valid: false, error: "Length" }],
    ["§PECI2014", { valid: false, error: "Characters" }],
];

describe("@publicprojects/nederland-paspoort-nummer-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("SPECI2014")).toEqual({ valid: true });
        expect(isValid("SPECI2014")).toBe(true);
        const id = NederlandPaspoortNummer.parse("SPECI2014");
        expect(id.value).toBe(compact("SPECI2014"));
        expect(id.value).toBe("SPECI2014");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(NederlandPaspoortNummer.tryParse("SPECI2014")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(NederlandPaspoortNummer.parse(compact("SPECI2014")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(NederlandPaspoortNummer.parse(value).value).toBe(compact(value));
        } else {
            expect(() => NederlandPaspoortNummer.parse(value)).toThrow(IdentifierError);
            try {
                NederlandPaspoortNummer.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(NederlandPaspoortNummer.tryParse(value)).toBeUndefined();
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
        const example = [..."SPECI2014"];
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
        expect(() => validate("\ud800" + "SPECI2014")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§PECI2014");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => NederlandPaspoortNummer.parse("§PECI2014")).toThrow(IdentifierError);
        try {
            NederlandPaspoortNummer.parse("§PECI2014");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(NederlandPaspoortNummer.tryParse("§PECI2014")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => NederlandPaspoortNummer.parse(undefined as unknown as string)).toThrow(/^NederlandPaspoortNummer\.parse:/);
        expect(() => NederlandPaspoortNummer.tryParse(undefined as unknown as string)).toThrow(/^NederlandPaspoortNummer\.tryParse:/);
    });
});

describe("@publicprojects/nederland-paspoort-nummer-with-typescript: scheme-specific cases", () => {
    test("rejects the letter o", () => {
        // The letter O is never used in a document number.
        expect(validate("SPOCI2014")).toEqual({ valid: false, error: "Structure" });
        // The second character must be a letter, not a digit.
        expect(validate("S1ECI2014")).toEqual({ valid: false, error: "Structure" });
        // The last character must be a digit.
        expect(validate("SPECI201X")).toEqual({ valid: false, error: "Structure" });
    });

    test("covers worked cases", () => {
        expect(validate("SPECI201")).toEqual({ valid: false, error: "Length" });
    });
});
