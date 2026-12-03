import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, LietuvaAsmensKodas, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["33309240064", { valid: true }],
    ["39001010841", { valid: true }],
    ["39001010590", { valid: true }],
    ["3900101000", { valid: false, error: "Length" }],
    ["3900101000x", { valid: false, error: "Characters" }],
    ["03309240064", { valid: false, error: "Structure" }],
    ["33319240064", { valid: false, error: "Date" }],
    ["13309240064", { valid: false, error: "Checksum" }],
    ["§3309240064", { valid: false, error: "Characters" }],
];

describe("@publicprojects/lietuva-asmens-kodas-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("33309240064")).toEqual({ valid: true });
        expect(isValid("33309240064")).toBe(true);
        const id = LietuvaAsmensKodas.parse("33309240064");
        expect(id.value).toBe(compact("33309240064"));
        expect(id.value).toBe("33309240064");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(LietuvaAsmensKodas.tryParse("33309240064")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(LietuvaAsmensKodas.parse(compact("33309240064")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(LietuvaAsmensKodas.parse(value).value).toBe(compact(value));
        } else {
            expect(() => LietuvaAsmensKodas.parse(value)).toThrow(IdentifierError);
            try {
                LietuvaAsmensKodas.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(LietuvaAsmensKodas.tryParse(value)).toBeUndefined();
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
        const example = [..."33309240064"];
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
        expect(() => validate("\ud800" + "33309240064")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§3309240064");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => LietuvaAsmensKodas.parse("§3309240064")).toThrow(IdentifierError);
        try {
            LietuvaAsmensKodas.parse("§3309240064");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(LietuvaAsmensKodas.tryParse("§3309240064")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => LietuvaAsmensKodas.parse(undefined as unknown as string)).toThrow(/^LietuvaAsmensKodas\.parse:/);
        expect(() => LietuvaAsmensKodas.tryParse(undefined as unknown as string)).toThrow(/^LietuvaAsmensKodas\.tryParse:/);
    });
});

describe("@publicprojects/lietuva-asmens-kodas-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("03309240064")).toEqual({ valid: false, error: "Structure" });
        expect(validate("33319240064")).toEqual({ valid: false, error: "Date" });
        expect(validate("13309240064")).toEqual({ valid: false, error: "Checksum" });
    });
});
