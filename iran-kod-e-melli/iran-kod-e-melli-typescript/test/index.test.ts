import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, IranKodEMelli, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["0499370899", { valid: true }],
    ["0499370898", { valid: false, error: "Checksum" }],
    ["1111111111", { valid: false, error: "Structure" }],
    ["049937089", { valid: false, error: "Length" }],
    ["049937089x", { valid: false, error: "Characters" }],
    ["0499370090", { valid: true }],
    ["0499370041", { valid: true }],
    ["0499370890", { valid: false, error: "Checksum" }],
    ["§499370899", { valid: false, error: "Characters" }],
];

describe("@publicprojects/iran-kod-e-melli-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("0499370899")).toEqual({ valid: true });
        expect(isValid("0499370899")).toBe(true);
        const id = IranKodEMelli.parse("0499370899");
        expect(id.value).toBe(compact("0499370899"));
        expect(id.value).toBe("0499370899");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(IranKodEMelli.tryParse("0499370899")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(IranKodEMelli.parse(compact("0499370899")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(IranKodEMelli.parse(value).value).toBe(compact(value));
        } else {
            expect(() => IranKodEMelli.parse(value)).toThrow(IdentifierError);
            try {
                IranKodEMelli.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(IranKodEMelli.tryParse(value)).toBeUndefined();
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
        const example = [..."0499370899"];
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
        expect(() => validate("\ud800" + "0499370899")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§499370899");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => IranKodEMelli.parse("§499370899")).toThrow(IdentifierError);
        try {
            IranKodEMelli.parse("§499370899");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(IranKodEMelli.tryParse("§499370899")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => IranKodEMelli.parse(undefined as unknown as string)).toThrow(/^IranKodEMelli\.parse:/);
        expect(() => IranKodEMelli.tryParse(undefined as unknown as string)).toThrow(/^IranKodEMelli\.tryParse:/);
    });
});

describe("@publicprojects/iran-kod-e-melli-with-typescript: scheme-specific cases", () => {
    test("checks repeated digits and low remainders", () => {
        expect(validate("0499370899")).toEqual({ valid: true });
        expect(validate("0499370090")).toEqual({ valid: true });
        expect(validate("0499370041")).toEqual({ valid: true });
        expect(validate("1111111111")).toEqual({ valid: false, error: "Structure" });
        expect(validate("0499370890")).toEqual({ valid: false, error: "Checksum" });
    });
});
