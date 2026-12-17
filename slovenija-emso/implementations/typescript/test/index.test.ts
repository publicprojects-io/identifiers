import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SlovenijaEmso, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["0101006500006", { valid: true }],
    ["0101006500007", { valid: false, error: "Checksum" }],
    ["3102006500006", { valid: false, error: "Date" }],
    ["010100650000", { valid: false, error: "Length" }],
    ["010100650000x", { valid: false, error: "Characters" }],
    ["2902000500004", { valid: true }],
    ["0101006500030", { valid: true }],
    ["0101006500090", { valid: false, error: "Checksum" }],
    ["2902900500004", { valid: false, error: "Date" }],
    ["§101006500006", { valid: false, error: "Characters" }],
];

describe("@publicprojects/slovenija-emso-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("0101006500006")).toEqual({ valid: true });
        expect(isValid("0101006500006")).toBe(true);
        const id = SlovenijaEmso.parse("0101006500006");
        expect(id.value).toBe(compact("0101006500006"));
        expect(id.value).toBe("0101006500006");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SlovenijaEmso.tryParse("0101006500006")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SlovenijaEmso.parse(compact("0101006500006")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SlovenijaEmso.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SlovenijaEmso.parse(value)).toThrow(IdentifierError);
            try {
                SlovenijaEmso.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SlovenijaEmso.tryParse(value)).toBeUndefined();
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
        const example = [..."0101006500006"];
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
        expect(() => validate("\ud800" + "0101006500006")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§101006500006");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SlovenijaEmso.parse("§101006500006")).toThrow(IdentifierError);
        try {
            SlovenijaEmso.parse("§101006500006");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SlovenijaEmso.tryParse("§101006500006")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SlovenijaEmso.parse(undefined as unknown as string)).toThrow(/^SlovenijaEmso\.parse:/);
        expect(() => SlovenijaEmso.tryParse(undefined as unknown as string)).toThrow(/^SlovenijaEmso\.tryParse:/);
    });
});

describe("@publicprojects/slovenija-emso-with-typescript: scheme-specific cases", () => {
    test("checks millennium year and unissued ten", () => {
        expect(validate("2902000500004")).toEqual({ valid: true });
        expect(validate("0101006500030")).toEqual({ valid: true });
        expect(validate("0101006500090")).toEqual({ valid: false, error: "Checksum" });
        expect(validate("2902900500004")).toEqual({ valid: false, error: "Date" });
    });
});
