import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, CostaRicaCedulaDeIdentidad, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["1-0613-0584", { valid: true }],
    ["1-613-584", { valid: true }],
    ["0106130584", { valid: true }],
    ["0006130584", { valid: false, error: "Structure" }],
    ["10613058", { valid: false, error: "Length" }],
    ["§-0613-0584", { valid: false, error: "Characters" }],
];

describe("@publicprojects/costa-rica-cedula-de-identidad-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("1-0613-0584")).toEqual({ valid: true });
        expect(isValid("1-0613-0584")).toBe(true);
        const id = CostaRicaCedulaDeIdentidad.parse("1-0613-0584");
        expect(id.value).toBe(compact("1-0613-0584"));
        expect(id.value).toBe("106130584");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(CostaRicaCedulaDeIdentidad.tryParse("1-0613-0584")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(CostaRicaCedulaDeIdentidad.parse(compact("1-0613-0584")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(CostaRicaCedulaDeIdentidad.parse(value).value).toBe(compact(value));
        } else {
            expect(() => CostaRicaCedulaDeIdentidad.parse(value)).toThrow(IdentifierError);
            try {
                CostaRicaCedulaDeIdentidad.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(CostaRicaCedulaDeIdentidad.tryParse(value)).toBeUndefined();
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
        const example = [..."1-0613-0584"];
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
        expect(() => validate("\ud800" + "1-0613-0584")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§-0613-0584");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => CostaRicaCedulaDeIdentidad.parse("§-0613-0584")).toThrow(IdentifierError);
        try {
            CostaRicaCedulaDeIdentidad.parse("§-0613-0584");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(CostaRicaCedulaDeIdentidad.tryParse("§-0613-0584")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => CostaRicaCedulaDeIdentidad.parse(undefined as unknown as string)).toThrow(/^CostaRicaCedulaDeIdentidad\.parse:/);
        expect(() => CostaRicaCedulaDeIdentidad.tryParse(undefined as unknown as string)).toThrow(/^CostaRicaCedulaDeIdentidad\.tryParse:/);
    });
});

describe("@publicprojects/costa-rica-cedula-de-identidad-with-typescript: scheme-specific cases", () => {
    test("reads the dashed form", () => {
        // The dashed form with short parts is zero-padded to nine digits.
        expect(compact("1-613-584")).toBe("106130584");
        // That padded form is then accepted.
        expect(validate("1-613-584")).toEqual({ valid: true });
        // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
        expect(compact("\u00a01-613-584\u3000")).toBe("106130584");
        expect(validate("\u00a01-613-584\u3000")).toEqual({ valid: true });
        expect(validate("\u001c1-613-584")).toEqual({ valid: false, error: "Characters" });
        // The ten-digit form with a leading zero is accepted.
        expect(validate("0106130584")).toEqual({ valid: true });
        // After the leading zero is dropped, province 0 remains, which does not exist.
        expect(validate("0006130584")).toEqual({ valid: false, error: "Structure" });
    });

    test("covers worked cases", () => {
        expect(validate("10613058")).toEqual({ valid: false, error: "Length" });
    });
});
