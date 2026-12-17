import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SlovenskoRodneCislo, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["736028/5163", { valid: true }],
    ["710319/2745", { valid: true }],
    ["535319/123", { valid: true }],
    ["710319/2746", { valid: false, error: "Checksum" }],
    ["711319/2745", { valid: false, error: "Date" }],
    ["710319/123", { valid: false, error: "Structure" }],
    ["71031927", { valid: false, error: "Length" }],
    ["530101/123", { valid: true }],
    ["540101/123", { valid: false, error: "Structure" }],
    ["047101/0012", { valid: true }],
    ["800101/0040", { valid: true }],
    ["010229/0016", { valid: false, error: "Date" }],
    ["736028/5164", { valid: false, error: "Checksum" }],
    ["§36028/5163", { valid: false, error: "Characters" }],
];

describe("@publicprojects/slovensko-rodne-cislo-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("736028/5163")).toEqual({ valid: true });
        expect(isValid("736028/5163")).toBe(true);
        const id = SlovenskoRodneCislo.parse("736028/5163");
        expect(id.value).toBe(compact("736028/5163"));
        expect(id.value).toBe("7360285163");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SlovenskoRodneCislo.tryParse("736028/5163")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SlovenskoRodneCislo.parse(compact("736028/5163")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SlovenskoRodneCislo.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SlovenskoRodneCislo.parse(value)).toThrow(IdentifierError);
            try {
                SlovenskoRodneCislo.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SlovenskoRodneCislo.tryParse(value)).toBeUndefined();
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
        const example = [..."736028/5163"];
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
        expect(() => validate("\ud800" + "736028/5163")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§36028/5163");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SlovenskoRodneCislo.parse("§36028/5163")).toThrow(IdentifierError);
        try {
            SlovenskoRodneCislo.parse("§36028/5163");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SlovenskoRodneCislo.tryParse("§36028/5163")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SlovenskoRodneCislo.parse(undefined as unknown as string)).toThrow(/^SlovenskoRodneCislo\.parse:/);
        expect(() => SlovenskoRodneCislo.tryParse(undefined as unknown as string)).toThrow(/^SlovenskoRodneCislo\.tryParse:/);
    });
});

describe("@publicprojects/slovensko-rodne-cislo-with-typescript: scheme-specific cases", () => {
    test("checks nine digit overflow month and mod11", () => {
        expect(validate("530101/123")).toEqual({ valid: true });
        expect(validate("540101/123")).toEqual({ valid: false, error: "Structure" });
        expect(validate("047101/0012")).toEqual({ valid: true });
        expect(validate("800101/0040")).toEqual({ valid: true });
        expect(validate("010229/0016")).toEqual({ valid: false, error: "Date" });
        expect(validate("736028/5164")).toEqual({ valid: false, error: "Checksum" });
    });
});
