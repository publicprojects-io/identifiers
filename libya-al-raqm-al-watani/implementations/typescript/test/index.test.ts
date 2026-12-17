import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, LibyaAlRaqmAlWatani, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["119800012345", { valid: true }],
    ["11980001234", { valid: false, error: "Length" }],
    ["319800012345", { valid: false, error: "Structure" }],
    ["118800012345", { valid: false, error: "Structure" }],
    ["220050012345", { valid: true }],
    ["§19800012345", { valid: false, error: "Characters" }],
];

describe("@publicprojects/libya-al-raqm-al-watani-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("119800012345")).toEqual({ valid: true });
        expect(isValid("119800012345")).toBe(true);
        const id = LibyaAlRaqmAlWatani.parse("119800012345");
        expect(id.value).toBe(compact("119800012345"));
        expect(id.value).toBe("119800012345");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(LibyaAlRaqmAlWatani.tryParse("119800012345")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(LibyaAlRaqmAlWatani.parse(compact("119800012345")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(LibyaAlRaqmAlWatani.parse(value).value).toBe(compact(value));
        } else {
            expect(() => LibyaAlRaqmAlWatani.parse(value)).toThrow(IdentifierError);
            try {
                LibyaAlRaqmAlWatani.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(LibyaAlRaqmAlWatani.tryParse(value)).toBeUndefined();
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
        const example = [..."119800012345"];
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
        expect(() => validate("\ud800" + "119800012345")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§19800012345");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => LibyaAlRaqmAlWatani.parse("§19800012345")).toThrow(IdentifierError);
        try {
            LibyaAlRaqmAlWatani.parse("§19800012345");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(LibyaAlRaqmAlWatani.tryParse("§19800012345")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => LibyaAlRaqmAlWatani.parse(undefined as unknown as string)).toThrow(/^LibyaAlRaqmAlWatani\.parse:/);
        expect(() => LibyaAlRaqmAlWatani.tryParse(undefined as unknown as string)).toThrow(/^LibyaAlRaqmAlWatani\.tryParse:/);
    });
});

describe("@publicprojects/libya-al-raqm-al-watani-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("11980001234")).toEqual({ valid: false, error: "Length" });
        expect(validate("319800012345")).toEqual({ valid: false, error: "Structure" });
        expect(validate("118800012345")).toEqual({ valid: false, error: "Structure" });
        expect(validate("220050012345")).toEqual({ valid: true });
    });
});
