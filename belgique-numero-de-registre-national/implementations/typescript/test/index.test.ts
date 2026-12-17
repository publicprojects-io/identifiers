import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, BelgiqueNumeroDeRegistreNational, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["85.07.30-033.28", { valid: true }],
    ["85.07.30-033.29", { valid: false, error: "Checksum" }],
    ["85.19.30-033.28", { valid: false, error: "Date" }],
    ["85.07.32-033.28", { valid: false, error: "Date" }],
    ["85.07.30-000.28", { valid: false, error: "Structure" }],
    ["85.07.30-033.2", { valid: false, error: "Length" }],
    ["85.07.30-033.2x", { valid: false, error: "Characters" }],
    ["20.01.01-001.37", { valid: true }],
    ["00.01.01-001.05", { valid: true }],
    ["85.27.30-033.71", { valid: true }],
    ["85.47.30-033.17", { valid: true }],
    ["85.00.00-001.38", { valid: true }],
    ["85.13.01-001.00", { valid: false, error: "Date" }],
    ["85.07.30-000.61", { valid: false, error: "Structure" }],
    ["§5.07.30-033.28", { valid: false, error: "Characters" }],
];

describe("@publicprojects/belgique-numero-de-registre-national-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("85.07.30-033.28")).toEqual({ valid: true });
        expect(isValid("85.07.30-033.28")).toBe(true);
        const id = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28");
        expect(id.value).toBe(compact("85.07.30-033.28"));
        expect(id.value).toBe("85073003328");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(BelgiqueNumeroDeRegistreNational.tryParse("85.07.30-033.28")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(BelgiqueNumeroDeRegistreNational.parse(compact("85.07.30-033.28")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(BelgiqueNumeroDeRegistreNational.parse(value).value).toBe(compact(value));
        } else {
            expect(() => BelgiqueNumeroDeRegistreNational.parse(value)).toThrow(IdentifierError);
            try {
                BelgiqueNumeroDeRegistreNational.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(BelgiqueNumeroDeRegistreNational.tryParse(value)).toBeUndefined();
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
        const example = [..."85.07.30-033.28"];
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
        expect(() => validate("\ud800" + "85.07.30-033.28")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§5.07.30-033.28");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")).toThrow(IdentifierError);
        try {
            BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(BelgiqueNumeroDeRegistreNational.tryParse("§5.07.30-033.28")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => BelgiqueNumeroDeRegistreNational.parse(undefined as unknown as string)).toThrow(/^BelgiqueNumeroDeRegistreNational\.parse:/);
        expect(() => BelgiqueNumeroDeRegistreNational.tryParse(undefined as unknown as string)).toThrow(/^BelgiqueNumeroDeRegistreNational\.tryParse:/);
    });
});

describe("@publicprojects/belgique-numero-de-registre-national-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("20.01.01-001.37")).toEqual({ valid: true });
    });

    test("checks century bis months and serial", () => {
        expect(validate("00.01.01-001.05")).toEqual({ valid: true });
        expect(validate("85.27.30-033.71")).toEqual({ valid: true });
        expect(validate("85.47.30-033.17")).toEqual({ valid: true });
        expect(validate("85.00.00-001.38")).toEqual({ valid: true });
        expect(validate("85.13.01-001.00")).toEqual({ valid: false, error: "Date" });
        expect(validate("85.07.30-000.61")).toEqual({ valid: false, error: "Structure" });
        expect(validate("85.07.30-033.29")).toEqual({ valid: false, error: "Checksum" });
    });
});
