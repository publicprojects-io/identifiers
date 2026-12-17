import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SenegalCarteDIdentiteBiometriqueCedeao, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1 01 19800115 12345 6", { valid: true }],
    ["1011980011512345", { valid: false, error: "Length" }],
    ["30119800115123456", { valid: false, error: "Structure" }],
    ["10119800230123456", { valid: false, error: "Date" }],
    ["21420000229000011", { valid: true }],
    ["§ 01 19800115 12345 6", { valid: false, error: "Characters" }],
];

describe("@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1 01 19800115 12345 6")).toEqual({ valid: true });
        expect(isValid("1 01 19800115 12345 6")).toBe(true);
        const id = SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6");
        expect(id.value).toBe(compact("1 01 19800115 12345 6"));
        expect(id.value).toBe("10119800115123456");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SenegalCarteDIdentiteBiometriqueCedeao.tryParse("1 01 19800115 12345 6")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SenegalCarteDIdentiteBiometriqueCedeao.parse(compact("1 01 19800115 12345 6")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SenegalCarteDIdentiteBiometriqueCedeao.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SenegalCarteDIdentiteBiometriqueCedeao.parse(value)).toThrow(IdentifierError);
            try {
                SenegalCarteDIdentiteBiometriqueCedeao.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SenegalCarteDIdentiteBiometriqueCedeao.tryParse(value)).toBeUndefined();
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
        const example = [..."1 01 19800115 12345 6"];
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
        expect(() => validate("\ud800" + "1 01 19800115 12345 6")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§ 01 19800115 12345 6");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SenegalCarteDIdentiteBiometriqueCedeao.parse("§ 01 19800115 12345 6")).toThrow(IdentifierError);
        try {
            SenegalCarteDIdentiteBiometriqueCedeao.parse("§ 01 19800115 12345 6");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SenegalCarteDIdentiteBiometriqueCedeao.tryParse("§ 01 19800115 12345 6")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SenegalCarteDIdentiteBiometriqueCedeao.parse(undefined as unknown as string)).toThrow(/^SenegalCarteDIdentiteBiometriqueCedeao\.parse:/);
        expect(() => SenegalCarteDIdentiteBiometriqueCedeao.tryParse(undefined as unknown as string)).toThrow(/^SenegalCarteDIdentiteBiometriqueCedeao\.tryParse:/);
    });
});

describe("@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("1011980011512345")).toEqual({ valid: false, error: "Length" });
        expect(validate("30119800115123456")).toEqual({ valid: false, error: "Structure" });
        expect(validate("10119800230123456")).toEqual({ valid: false, error: "Date" });
        expect(validate("21420000229000011")).toEqual({ valid: true });
    });
});
