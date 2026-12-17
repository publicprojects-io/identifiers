import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, LatvijaPersonasKods, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["161175-19997", { valid: true }],
    ["32123456789", { valid: true }],
    ["161175-19998", { valid: false, error: "Checksum" }],
    ["311175-19997", { valid: false, error: "Date" }],
    ["161175-39997", { valid: false, error: "Structure" }],
    ["161175-1999", { valid: false, error: "Length" }],
    ["161175-1999x", { valid: false, error: "Characters" }],
    ["32009999999", { valid: true }],
    ["290200-20017", { valid: true }],
    ["290200-00017", { valid: false, error: "Date" }],
    ["§61175-19997", { valid: false, error: "Characters" }],
];

describe("@publicprojects/latvija-personas-kods-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("161175-19997")).toEqual({ valid: true });
        expect(isValid("161175-19997")).toBe(true);
        const id = LatvijaPersonasKods.parse("161175-19997");
        expect(id.value).toBe(compact("161175-19997"));
        expect(id.value).toBe("16117519997");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(LatvijaPersonasKods.tryParse("161175-19997")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(LatvijaPersonasKods.parse(compact("161175-19997")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(LatvijaPersonasKods.parse(value).value).toBe(compact(value));
        } else {
            expect(() => LatvijaPersonasKods.parse(value)).toThrow(IdentifierError);
            try {
                LatvijaPersonasKods.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(LatvijaPersonasKods.tryParse(value)).toBeUndefined();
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
        const example = [..."161175-19997"];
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
        expect(() => validate("\ud800" + "161175-19997")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§61175-19997");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => LatvijaPersonasKods.parse("§61175-19997")).toThrow(IdentifierError);
        try {
            LatvijaPersonasKods.parse("§61175-19997");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(LatvijaPersonasKods.tryParse("§61175-19997")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => LatvijaPersonasKods.parse(undefined as unknown as string)).toThrow(/^LatvijaPersonasKods\.parse:/);
        expect(() => LatvijaPersonasKods.tryParse(undefined as unknown as string)).toThrow(/^LatvijaPersonasKods\.tryParse:/);
    });
});

describe("@publicprojects/latvija-personas-kods-with-typescript: scheme-specific cases", () => {
    test("checks modern prefix and legacy century", () => {
        expect(validate("32009999999")).toEqual({ valid: true });
        expect(validate("290200-20017")).toEqual({ valid: true });
        expect(validate("290200-00017")).toEqual({ valid: false, error: "Date" });
        expect(validate("161175-39997")).toEqual({ valid: false, error: "Structure" });
        expect(validate("161175-19998")).toEqual({ valid: false, error: "Checksum" });
    });
});
