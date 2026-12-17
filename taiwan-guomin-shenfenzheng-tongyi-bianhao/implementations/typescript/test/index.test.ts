import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, TaiwanGuominShenfenzhengTongyiBianhao, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["A123456789", { valid: true }],
    ["A12345678", { valid: false, error: "Length" }],
    ["0123456789", { valid: false, error: "Structure" }],
    ["B123456789", { valid: false, error: "Checksum" }],
    ["§123456789", { valid: false, error: "Characters" }],
];

describe("@publicprojects/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("A123456789")).toEqual({ valid: true });
        expect(isValid("A123456789")).toBe(true);
        const id = TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789");
        expect(id.value).toBe(compact("A123456789"));
        expect(id.value).toBe("A123456789");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(TaiwanGuominShenfenzhengTongyiBianhao.tryParse("A123456789")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(TaiwanGuominShenfenzhengTongyiBianhao.parse(compact("A123456789")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(TaiwanGuominShenfenzhengTongyiBianhao.parse(value).value).toBe(compact(value));
        } else {
            expect(() => TaiwanGuominShenfenzhengTongyiBianhao.parse(value)).toThrow(IdentifierError);
            try {
                TaiwanGuominShenfenzhengTongyiBianhao.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(TaiwanGuominShenfenzhengTongyiBianhao.tryParse(value)).toBeUndefined();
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
        const example = [..."A123456789"];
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
        expect(() => validate("\ud800" + "A123456789")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§123456789");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789")).toThrow(IdentifierError);
        try {
            TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(TaiwanGuominShenfenzhengTongyiBianhao.tryParse("§123456789")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => TaiwanGuominShenfenzhengTongyiBianhao.parse(undefined as unknown as string)).toThrow(/^TaiwanGuominShenfenzhengTongyiBianhao\.parse:/);
        expect(() => TaiwanGuominShenfenzhengTongyiBianhao.tryParse(undefined as unknown as string)).toThrow(/^TaiwanGuominShenfenzhengTongyiBianhao\.tryParse:/);
    });
});

describe("@publicprojects/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("0123456789")).toEqual({ valid: false, error: "Structure" });
        expect(validate("B123456789")).toEqual({ valid: false, error: "Checksum" });
    });
});
