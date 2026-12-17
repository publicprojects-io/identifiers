import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, AlKuwaytAlRaqmAlMadani, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["290011501239", { valid: true }],
    ["29001150123", { valid: false, error: "Length" }],
    ["190011501239", { valid: false, error: "Structure" }],
    ["290013501239", { valid: false, error: "Date" }],
    ["290011501238", { valid: false, error: "Checksum" }],
    ["290011501247", { valid: true }],
    ["000000000027", { valid: false, error: "Structure" }],
    ["§90011501239", { valid: false, error: "Characters" }],
];

describe("@publicprojects/al-kuwayt-al-raqm-al-madani-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("290011501239")).toEqual({ valid: true });
        expect(isValid("290011501239")).toBe(true);
        const id = AlKuwaytAlRaqmAlMadani.parse("290011501239");
        expect(id.value).toBe(compact("290011501239"));
        expect(id.value).toBe("290011501239");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(AlKuwaytAlRaqmAlMadani.tryParse("290011501239")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(AlKuwaytAlRaqmAlMadani.parse(compact("290011501239")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(AlKuwaytAlRaqmAlMadani.parse(value).value).toBe(compact(value));
        } else {
            expect(() => AlKuwaytAlRaqmAlMadani.parse(value)).toThrow(IdentifierError);
            try {
                AlKuwaytAlRaqmAlMadani.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(AlKuwaytAlRaqmAlMadani.tryParse(value)).toBeUndefined();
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
        const example = [..."290011501239"];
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
        expect(() => validate("\ud800" + "290011501239")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§90011501239");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => AlKuwaytAlRaqmAlMadani.parse("§90011501239")).toThrow(IdentifierError);
        try {
            AlKuwaytAlRaqmAlMadani.parse("§90011501239");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(AlKuwaytAlRaqmAlMadani.tryParse("§90011501239")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => AlKuwaytAlRaqmAlMadani.parse(undefined as unknown as string)).toThrow(/^AlKuwaytAlRaqmAlMadani\.parse:/);
        expect(() => AlKuwaytAlRaqmAlMadani.tryParse(undefined as unknown as string)).toThrow(/^AlKuwaytAlRaqmAlMadani\.tryParse:/);
    });
});

describe("@publicprojects/al-kuwayt-al-raqm-al-madani-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("29001150123")).toEqual({ valid: false, error: "Length" });
        expect(validate("190011501239")).toEqual({ valid: false, error: "Structure" });
        expect(validate("290013501239")).toEqual({ valid: false, error: "Date" });
        expect(validate("290011501238")).toEqual({ valid: false, error: "Checksum" });
        expect(validate("290011501247")).toEqual({ valid: true });
        expect(validate("000000000027")).toEqual({ valid: false, error: "Structure" });
    });
});
