import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SverigePersonnummer, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["811218-9876", { valid: true }],
    ["811228-9874", { valid: true }],
    ["19811228-9874", { valid: true }],
    ["198112289874", { valid: true }],
    ["198102909874", { valid: false, error: "Date" }],
    ["811228-9875", { valid: false, error: "Checksum" }],
    ["19810230-9874", { valid: false, error: "Date" }],
    ["811228-987", { valid: false, error: "Length" }],
    ["81122x-9874", { valid: false, error: "Characters" }],
    ["811218+9876", { valid: true }],
    ["811278-9873", { valid: true }],
    ["20000229-2399", { valid: true }],
    ["19000229-2399", { valid: false, error: "Date" }],
    ["19811218-9877", { valid: false, error: "Checksum" }],
    ["§11218-9876", { valid: false, error: "Characters" }],
];

describe("@publicprojects/sverige-personnummer-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("811218-9876")).toEqual({ valid: true });
        expect(isValid("811218-9876")).toBe(true);
        const id = SverigePersonnummer.parse("811218-9876");
        expect(id.value).toBe(compact("811218-9876"));
        expect(id.value).toBe("8112189876");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SverigePersonnummer.tryParse("811218-9876")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SverigePersonnummer.parse(compact("811218-9876")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SverigePersonnummer.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SverigePersonnummer.parse(value)).toThrow(IdentifierError);
            try {
                SverigePersonnummer.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SverigePersonnummer.tryParse(value)).toBeUndefined();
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
        const example = [..."811218-9876"];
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
        expect(() => validate("\ud800" + "811218-9876")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§11218-9876");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SverigePersonnummer.parse("§11218-9876")).toThrow(IdentifierError);
        try {
            SverigePersonnummer.parse("§11218-9876");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SverigePersonnummer.tryParse("§11218-9876")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SverigePersonnummer.parse(undefined as unknown as string)).toThrow(/^SverigePersonnummer\.parse:/);
        expect(() => SverigePersonnummer.tryParse(undefined as unknown as string)).toThrow(/^SverigePersonnummer\.tryParse:/);
    });
});

describe("@publicprojects/sverige-personnummer-with-typescript: scheme-specific cases", () => {
    test("checks plus coordination and leap years", () => {
        expect(validate("811218+9876")).toEqual({ valid: true });
        expect(validate("811278-9873")).toEqual({ valid: true });
        expect(validate("20000229-2399")).toEqual({ valid: true });
        expect(validate("19000229-2399")).toEqual({ valid: false, error: "Date" });
        expect(validate("19811218-9877")).toEqual({ valid: false, error: "Checksum" });
    });
});
