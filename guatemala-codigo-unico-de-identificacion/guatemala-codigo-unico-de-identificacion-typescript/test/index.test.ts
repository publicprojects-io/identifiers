import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, GuatemalaCodigoUnicoDeIdentificacion, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["2643 13860 0101", { valid: true }],
    ["2643138602301", { valid: false, error: "Structure" }],
    ["2643138600118", { valid: false, error: "Structure" }],
    ["2643138600117", { valid: true }],
    ["264313860010", { valid: false, error: "Length" }],
    ["§643 13860 0101", { valid: false, error: "Characters" }],
];

describe("@publicprojects/guatemala-codigo-unico-de-identificacion-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("2643 13860 0101")).toEqual({ valid: true });
        expect(isValid("2643 13860 0101")).toBe(true);
        const id = GuatemalaCodigoUnicoDeIdentificacion.parse("2643 13860 0101");
        expect(id.value).toBe(compact("2643 13860 0101"));
        expect(id.value).toBe("2643138600101");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(GuatemalaCodigoUnicoDeIdentificacion.tryParse("2643 13860 0101")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(GuatemalaCodigoUnicoDeIdentificacion.parse(compact("2643 13860 0101")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(GuatemalaCodigoUnicoDeIdentificacion.parse(value).value).toBe(compact(value));
        } else {
            expect(() => GuatemalaCodigoUnicoDeIdentificacion.parse(value)).toThrow(IdentifierError);
            try {
                GuatemalaCodigoUnicoDeIdentificacion.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(GuatemalaCodigoUnicoDeIdentificacion.tryParse(value)).toBeUndefined();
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
        const example = [..."2643 13860 0101"];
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
        expect(() => validate("\ud800" + "2643 13860 0101")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§643 13860 0101");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => GuatemalaCodigoUnicoDeIdentificacion.parse("§643 13860 0101")).toThrow(IdentifierError);
        try {
            GuatemalaCodigoUnicoDeIdentificacion.parse("§643 13860 0101");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(GuatemalaCodigoUnicoDeIdentificacion.tryParse("§643 13860 0101")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => GuatemalaCodigoUnicoDeIdentificacion.parse(undefined as unknown as string)).toThrow(/^GuatemalaCodigoUnicoDeIdentificacion\.parse:/);
        expect(() => GuatemalaCodigoUnicoDeIdentificacion.tryParse(undefined as unknown as string)).toThrow(/^GuatemalaCodigoUnicoDeIdentificacion\.tryParse:/);
    });
});

describe("@publicprojects/guatemala-codigo-unico-de-identificacion-with-typescript: scheme-specific cases", () => {
    test("checks department and municipality", () => {
        // Department 23 does not exist.
        expect(validate("2643138602301")).toEqual({ valid: false, error: "Structure" });
        // Department 01 has only 17 municipalities, so 18 is out of range.
        expect(validate("2643138600118")).toEqual({ valid: false, error: "Structure" });
        // Municipality 17, the last one in department 01, is accepted.
        expect(validate("2643138600117")).toEqual({ valid: true });
    });

    test("covers worked cases", () => {
        expect(validate("264313860010")).toEqual({ valid: false, error: "Length" });
    });
});
