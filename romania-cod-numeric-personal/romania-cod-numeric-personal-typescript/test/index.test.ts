import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, RomaniaCodNumericPersonal, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1800101221144", { valid: true }],
    ["1800101221145", { valid: false, error: "Checksum" }],
    ["1800101991144", { valid: false, error: "Structure" }],
    ["1800231221144", { valid: false, error: "Date" }],
    ["180010122114", { valid: false, error: "Length" }],
    ["180010122114x", { valid: false, error: "Characters" }],
    ["5000229510010", { valid: true }],
    ["7990229010012", { valid: true }],
    ["1800101010041", { valid: true }],
    ["0800101221144", { valid: false, error: "Structure" }],
    ["1800101471144", { valid: false, error: "Structure" }],
    ["3000229010010", { valid: false, error: "Date" }],
    ["§800101221144", { valid: false, error: "Characters" }],
];

describe("@publicprojects/romania-cod-numeric-personal-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1800101221144")).toEqual({ valid: true });
        expect(isValid("1800101221144")).toBe(true);
        const id = RomaniaCodNumericPersonal.parse("1800101221144");
        expect(id.value).toBe(compact("1800101221144"));
        expect(id.value).toBe("1800101221144");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(RomaniaCodNumericPersonal.tryParse("1800101221144")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(RomaniaCodNumericPersonal.parse(compact("1800101221144")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(RomaniaCodNumericPersonal.parse(value).value).toBe(compact(value));
        } else {
            expect(() => RomaniaCodNumericPersonal.parse(value)).toThrow(IdentifierError);
            try {
                RomaniaCodNumericPersonal.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(RomaniaCodNumericPersonal.tryParse(value)).toBeUndefined();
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
        const example = [..."1800101221144"];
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
        expect(() => validate("\ud800" + "1800101221144")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§800101221144");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => RomaniaCodNumericPersonal.parse("§800101221144")).toThrow(IdentifierError);
        try {
            RomaniaCodNumericPersonal.parse("§800101221144");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(RomaniaCodNumericPersonal.tryParse("§800101221144")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => RomaniaCodNumericPersonal.parse(undefined as unknown as string)).toThrow(/^RomaniaCodNumericPersonal\.parse:/);
        expect(() => RomaniaCodNumericPersonal.tryParse(undefined as unknown as string)).toThrow(/^RomaniaCodNumericPersonal\.tryParse:/);
    });
});

describe("@publicprojects/romania-cod-numeric-personal-with-typescript: scheme-specific cases", () => {
    test("checks counties foreigners and remainder ten", () => {
        expect(validate("5000229510010")).toEqual({ valid: true });
        expect(validate("7990229010012")).toEqual({ valid: true });
        expect(validate("1800101010041")).toEqual({ valid: true });
        expect(validate("0800101221144")).toEqual({ valid: false, error: "Structure" });
        expect(validate("1800101471144")).toEqual({ valid: false, error: "Structure" });
        expect(validate("3000229010010")).toEqual({ valid: false, error: "Date" });
        expect(validate("1800101221145")).toEqual({ valid: false, error: "Checksum" });
    });
});
