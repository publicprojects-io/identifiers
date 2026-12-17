import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, YisraelTeudatZehut, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["000000018", { valid: true }],
    ["123456782", { valid: true }],
    ["123456783", { valid: false, error: "Checksum" }],
    ["18", { valid: false, error: "Length" }],
    ["12345678x", { valid: false, error: "Characters" }],
    ["000000019", { valid: false, error: "Checksum" }],
    ["§00000018", { valid: false, error: "Characters" }],
];

describe("@publicprojects/yisrael-teudat-zehut-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("000000018")).toEqual({ valid: true });
        expect(isValid("000000018")).toBe(true);
        const id = YisraelTeudatZehut.parse("000000018");
        expect(id.value).toBe(compact("000000018"));
        expect(id.value).toBe("000000018");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(YisraelTeudatZehut.tryParse("000000018")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(YisraelTeudatZehut.parse(compact("000000018")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(YisraelTeudatZehut.parse(value).value).toBe(compact(value));
        } else {
            expect(() => YisraelTeudatZehut.parse(value)).toThrow(IdentifierError);
            try {
                YisraelTeudatZehut.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(YisraelTeudatZehut.tryParse(value)).toBeUndefined();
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
        const example = [..."000000018"];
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
        expect(() => validate("\ud800" + "000000018")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§00000018");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => YisraelTeudatZehut.parse("§00000018")).toThrow(IdentifierError);
        try {
            YisraelTeudatZehut.parse("§00000018");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(YisraelTeudatZehut.tryParse("§00000018")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => YisraelTeudatZehut.parse(undefined as unknown as string)).toThrow(/^YisraelTeudatZehut\.parse:/);
        expect(() => YisraelTeudatZehut.tryParse(undefined as unknown as string)).toThrow(/^YisraelTeudatZehut\.tryParse:/);
    });
});

describe("@publicprojects/yisrael-teudat-zehut-with-typescript: scheme-specific cases", () => {
    test("checks nine digits and luhn", () => {
        expect(validate("000000018")).toEqual({ valid: true });
        expect(validate("18")).toEqual({ valid: false, error: "Length" });
        expect(validate("000000019")).toEqual({ valid: false, error: "Checksum" });
    });
});
