import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, NederlandBurgerserviceNummer, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["111222333", { valid: true }],
    ["111222334", { valid: false, error: "Checksum" }],
    ["000000000", { valid: false, error: "Checksum" }],
    ["11122233", { valid: false, error: "Length" }],
    ["11122233a", { valid: false, error: "Characters" }],
    ["§11222333", { valid: false, error: "Characters" }],
];

describe("@publicprojects/nederland-burgerservice-nummer-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("111222333")).toEqual({ valid: true });
        expect(isValid("111222333")).toBe(true);
        const id = NederlandBurgerserviceNummer.parse("111222333");
        expect(id.value).toBe(compact("111222333"));
        expect(id.value).toBe("111222333");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(NederlandBurgerserviceNummer.tryParse("111222333")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(NederlandBurgerserviceNummer.parse(compact("111222333")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(NederlandBurgerserviceNummer.parse(value).value).toBe(compact(value));
        } else {
            expect(() => NederlandBurgerserviceNummer.parse(value)).toThrow(IdentifierError);
            try {
                NederlandBurgerserviceNummer.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(NederlandBurgerserviceNummer.tryParse(value)).toBeUndefined();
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
        const example = [..."111222333"];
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
        expect(() => validate("\ud800" + "111222333")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§11222333");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => NederlandBurgerserviceNummer.parse("§11222333")).toThrow(IdentifierError);
        try {
            NederlandBurgerserviceNummer.parse("§11222333");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(NederlandBurgerserviceNummer.tryParse("§11222333")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => NederlandBurgerserviceNummer.parse(undefined as unknown as string)).toThrow(/^NederlandBurgerserviceNummer\.parse:/);
        expect(() => NederlandBurgerserviceNummer.tryParse(undefined as unknown as string)).toThrow(/^NederlandBurgerserviceNummer\.tryParse:/);
    });
});

describe("@publicprojects/nederland-burgerservice-nummer-with-typescript: scheme-specific cases", () => {
    test("checks elfproef and rejects all zeros", () => {
        expect(validate("111222333")).toEqual({ valid: true });
        expect(validate("000000000")).toEqual({ valid: false, error: "Checksum" });
        expect(validate("111222334")).toEqual({ valid: false, error: "Checksum" });
    });
});
