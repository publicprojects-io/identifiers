import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, UkrayinaRnokpp, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["3006321856", { valid: true }],
    ["300632185", { valid: false, error: "Length" }],
    ["0006321856", { valid: false, error: "Checksum" }],
    ["§006321856", { valid: false, error: "Characters" }],
];

describe("@publicprojects/ukrayina-rnokpp-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("3006321856")).toEqual({ valid: true });
        expect(isValid("3006321856")).toBe(true);
        const id = UkrayinaRnokpp.parse("3006321856");
        expect(id.value).toBe(compact("3006321856"));
        expect(id.value).toBe("3006321856");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(UkrayinaRnokpp.tryParse("3006321856")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(UkrayinaRnokpp.parse(compact("3006321856")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(UkrayinaRnokpp.parse(value).value).toBe(compact(value));
        } else {
            expect(() => UkrayinaRnokpp.parse(value)).toThrow(IdentifierError);
            try {
                UkrayinaRnokpp.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(UkrayinaRnokpp.tryParse(value)).toBeUndefined();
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
        const example = [..."3006321856"];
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
        expect(() => validate("\ud800" + "3006321856")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§006321856");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => UkrayinaRnokpp.parse("§006321856")).toThrow(IdentifierError);
        try {
            UkrayinaRnokpp.parse("§006321856");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(UkrayinaRnokpp.tryParse("§006321856")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => UkrayinaRnokpp.parse(undefined as unknown as string)).toThrow(/^UkrayinaRnokpp\.parse:/);
        expect(() => UkrayinaRnokpp.tryParse(undefined as unknown as string)).toThrow(/^UkrayinaRnokpp\.tryParse:/);
    });
});

describe("@publicprojects/ukrayina-rnokpp-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("300632185")).toEqual({ valid: false, error: "Length" });
        expect(validate("0006321856")).toEqual({ valid: false, error: "Checksum" });
    });
});
