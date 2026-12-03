import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, MalaysiaKadPengenalan, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["800101-14-5678", { valid: true }],
    ["801301-14-5678", { valid: false, error: "Date" }],
    ["800431-14-5678", { valid: false, error: "Date" }],
    ["800101-14-567", { valid: false, error: "Length" }],
    ["800101-14-567x", { valid: false, error: "Characters" }],
    ["990229-14-5678", { valid: true }],
    ["800230-14-5678", { valid: false, error: "Date" }],
    ["§00101-14-5678", { valid: false, error: "Characters" }],
];

describe("@publicprojects/malaysia-kad-pengenalan-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("800101-14-5678")).toEqual({ valid: true });
        expect(isValid("800101-14-5678")).toBe(true);
        const id = MalaysiaKadPengenalan.parse("800101-14-5678");
        expect(id.value).toBe(compact("800101-14-5678"));
        expect(id.value).toBe("800101145678");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(MalaysiaKadPengenalan.tryParse("800101-14-5678")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(MalaysiaKadPengenalan.parse(compact("800101-14-5678")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(MalaysiaKadPengenalan.parse(value).value).toBe(compact(value));
        } else {
            expect(() => MalaysiaKadPengenalan.parse(value)).toThrow(IdentifierError);
            try {
                MalaysiaKadPengenalan.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(MalaysiaKadPengenalan.tryParse(value)).toBeUndefined();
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
        const example = [..."800101-14-5678"];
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
        expect(() => validate("\ud800" + "800101-14-5678")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§00101-14-5678");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => MalaysiaKadPengenalan.parse("§00101-14-5678")).toThrow(IdentifierError);
        try {
            MalaysiaKadPengenalan.parse("§00101-14-5678");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(MalaysiaKadPengenalan.tryParse("§00101-14-5678")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => MalaysiaKadPengenalan.parse(undefined as unknown as string)).toThrow(/^MalaysiaKadPengenalan\.parse:/);
        expect(() => MalaysiaKadPengenalan.tryParse(undefined as unknown as string)).toThrow(/^MalaysiaKadPengenalan\.tryParse:/);
    });
});

describe("@publicprojects/malaysia-kad-pengenalan-with-typescript: scheme-specific cases", () => {
    test("checks month day and leap day", () => {
        expect(validate("800101-14-5678")).toEqual({ valid: true });
        expect(validate("990229-14-5678")).toEqual({ valid: true });
        expect(validate("800230-14-5678")).toEqual({ valid: false, error: "Date" });
    });
});
