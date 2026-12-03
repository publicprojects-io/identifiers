import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, MexicoClaveUnicaDeRegistroDePoblacion, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["GODE561231HDFRRN00", { valid: true }],
    ["HEGG560427MVZRRL04", { valid: true }],
    ["GODE561231HDFRRN0", { valid: false, error: "Length" }],
    ["0ODE561231HDFRRN00", { valid: false, error: "Structure" }],
    ["GODE560231HDFRRN00", { valid: false, error: "Date" }],
    ["AODE561231HDFRRN00", { valid: false, error: "Checksum" }],
    ["GODE560229XDFRRN04", { valid: true }],
    ["GODE561231ÑDFRRN00", { valid: false, error: "Structure" }],
    ["GODE561231ZDFRRN00", { valid: false, error: "Structure" }],
    ["§ODE561231HDFRRN00", { valid: false, error: "Characters" }],
];

describe("@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("GODE561231HDFRRN00")).toEqual({ valid: true });
        expect(isValid("GODE561231HDFRRN00")).toBe(true);
        const id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
        expect(id.value).toBe(compact("GODE561231HDFRRN00"));
        expect(id.value).toBe("GODE561231HDFRRN00");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("GODE561231HDFRRN00")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(MexicoClaveUnicaDeRegistroDePoblacion.parse(compact("GODE561231HDFRRN00")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(MexicoClaveUnicaDeRegistroDePoblacion.parse(value).value).toBe(compact(value));
        } else {
            expect(() => MexicoClaveUnicaDeRegistroDePoblacion.parse(value)).toThrow(IdentifierError);
            try {
                MexicoClaveUnicaDeRegistroDePoblacion.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(MexicoClaveUnicaDeRegistroDePoblacion.tryParse(value)).toBeUndefined();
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
        const example = [..."GODE561231HDFRRN00"];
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
        expect(() => validate("\ud800" + "GODE561231HDFRRN00")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§ODE561231HDFRRN00");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00")).toThrow(IdentifierError);
        try {
            MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("§ODE561231HDFRRN00")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => MexicoClaveUnicaDeRegistroDePoblacion.parse(undefined as unknown as string)).toThrow(/^MexicoClaveUnicaDeRegistroDePoblacion\.parse:/);
        expect(() => MexicoClaveUnicaDeRegistroDePoblacion.tryParse(undefined as unknown as string)).toThrow(/^MexicoClaveUnicaDeRegistroDePoblacion\.tryParse:/);
    });
});

describe("@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("GODE561231HDFRRN0")).toEqual({ valid: false, error: "Length" });
        expect(validate("0ODE561231HDFRRN00")).toEqual({ valid: false, error: "Structure" });
        expect(validate("GODE560231HDFRRN00")).toEqual({ valid: false, error: "Date" });
        expect(validate("AODE561231HDFRRN00")).toEqual({ valid: false, error: "Checksum" });
    });

    test("checks sex letter and enye", () => {
        expect(validate("GODE560229XDFRRN04")).toEqual({ valid: true });
        expect(validate("GODE561231\u00d1DFRRN00")).toEqual({ valid: false, error: "Structure" });
        expect(validate("GODE561231ZDFRRN00")).toEqual({ valid: false, error: "Structure" });
    });
});
