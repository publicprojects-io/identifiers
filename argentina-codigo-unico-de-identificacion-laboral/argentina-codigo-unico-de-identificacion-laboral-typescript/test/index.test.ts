import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, ArgentinaCodigoUnicoDeIdentificacionLaboral, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["20-12345678-6", { valid: true }],
    ["2012345678", { valid: false, error: "Length" }],
    ["00123456786", { valid: false, error: "Structure" }],
    ["30123456786", { valid: false, error: "Checksum" }],
    ["§0-12345678-6", { valid: false, error: "Characters" }],
];

describe("@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("20-12345678-6")).toEqual({ valid: true });
        expect(isValid("20-12345678-6")).toBe(true);
        const id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6");
        expect(id.value).toBe(compact("20-12345678-6"));
        expect(id.value).toBe("20123456786");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("20-12345678-6")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(compact("20-12345678-6")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value).value).toBe(compact(value));
        } else {
            expect(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value)).toThrow(IdentifierError);
            try {
                ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse(value)).toBeUndefined();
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
        const example = [..."20-12345678-6"];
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
        expect(() => validate("\ud800" + "20-12345678-6")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§0-12345678-6");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6")).toThrow(IdentifierError);
        try {
            ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("§0-12345678-6")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(undefined as unknown as string)).toThrow(/^ArgentinaCodigoUnicoDeIdentificacionLaboral\.parse:/);
        expect(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse(undefined as unknown as string)).toThrow(/^ArgentinaCodigoUnicoDeIdentificacionLaboral\.tryParse:/);
    });
});

describe("@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("2012345678")).toEqual({ valid: false, error: "Length" });
        expect(validate("00123456786")).toEqual({ valid: false, error: "Structure" });
        expect(validate("30123456786")).toEqual({ valid: false, error: "Checksum" });
    });
});
