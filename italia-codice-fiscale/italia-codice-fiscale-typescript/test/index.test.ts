import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, ItaliaCodiceFiscale, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["RSSMRA85T10A562S", { valid: true }],
    ["RSSMRA85T10A562T", { valid: false, error: "Checksum" }],
    ["RSSMRA85F10A562S", { valid: false, error: "Date" }],
    ["RSSMRA85T32A562S", { valid: false, error: "Date" }],
    ["1SSMRA85T10A562S", { valid: false, error: "Structure" }],
    ["RSSMRA85T10A562", { valid: false, error: "Length" }],
    ["rssmra85t10a562s", { valid: false, error: "Characters" }],
    ["RSSMRA62B25E205I", { valid: true }],
    ["RSSMRA62B25E205Y", { valid: false, error: "Checksum" }],
    ["RSSMRA85T50A562W", { valid: true }],
    ["RSSMRA85T10A56NH", { valid: true }],
    ["RSSMRA85G10A562S", { valid: false, error: "Date" }],
    ["RSSMRA85B70A562S", { valid: false, error: "Date" }],
    ["RSSMRA85T101562S", { valid: false, error: "Structure" }],
    ["§SSMRA85T10A562S", { valid: false, error: "Characters" }],
];

describe("@publicprojects/italia-codice-fiscale-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("RSSMRA85T10A562S")).toEqual({ valid: true });
        expect(isValid("RSSMRA85T10A562S")).toBe(true);
        const id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S");
        expect(id.value).toBe(compact("RSSMRA85T10A562S"));
        expect(id.value).toBe("RSSMRA85T10A562S");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(ItaliaCodiceFiscale.tryParse("RSSMRA85T10A562S")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(ItaliaCodiceFiscale.parse(compact("RSSMRA85T10A562S")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(ItaliaCodiceFiscale.parse(value).value).toBe(compact(value));
        } else {
            expect(() => ItaliaCodiceFiscale.parse(value)).toThrow(IdentifierError);
            try {
                ItaliaCodiceFiscale.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(ItaliaCodiceFiscale.tryParse(value)).toBeUndefined();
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
        const example = [..."RSSMRA85T10A562S"];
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
        expect(() => validate("\ud800" + "RSSMRA85T10A562S")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§SSMRA85T10A562S");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => ItaliaCodiceFiscale.parse("§SSMRA85T10A562S")).toThrow(IdentifierError);
        try {
            ItaliaCodiceFiscale.parse("§SSMRA85T10A562S");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(ItaliaCodiceFiscale.tryParse("§SSMRA85T10A562S")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => ItaliaCodiceFiscale.parse(undefined as unknown as string)).toThrow(/^ItaliaCodiceFiscale\.parse:/);
        expect(() => ItaliaCodiceFiscale.tryParse(undefined as unknown as string)).toThrow(/^ItaliaCodiceFiscale\.tryParse:/);
    });
});

describe("@publicprojects/italia-codice-fiscale-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("RSSMRA62B25E205I")).toEqual({ valid: true });
        expect(validate("RSSMRA62B25E205Y")).toEqual({ valid: false, error: "Checksum" });
    });

    test("checks female day and omocodia", () => {
        expect(validate("RSSMRA85T50A562W")).toEqual({ valid: true });
        expect(validate("RSSMRA85T10A56NH")).toEqual({ valid: true });
        expect(validate("RSSMRA85G10A562S")).toEqual({ valid: false, error: "Date" });
        expect(validate("RSSMRA85B70A562S")).toEqual({ valid: false, error: "Date" });
        expect(validate("RSSMRA85T101562S")).toEqual({ valid: false, error: "Structure" });
    });
});
