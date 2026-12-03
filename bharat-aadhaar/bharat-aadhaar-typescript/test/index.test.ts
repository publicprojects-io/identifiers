import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, BharatAadhaar, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["2341 2341 2346", { valid: true }],
    ["2345678901", { valid: false, error: "Length" }],
    ["23456789012x", { valid: false, error: "Characters" }],
    ["1341 2341 2346", { valid: false, error: "Structure" }],
    ["2341 2341 2345", { valid: false, error: "Checksum" }],
    ["§341 2341 2346", { valid: false, error: "Characters" }],
];

describe("@publicprojects/bharat-aadhaar-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("2341 2341 2346")).toEqual({ valid: true });
        expect(isValid("2341 2341 2346")).toBe(true);
        const id = BharatAadhaar.parse("2341 2341 2346");
        expect(id.value).toBe(compact("2341 2341 2346"));
        expect(id.value).toBe("234123412346");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(BharatAadhaar.tryParse("2341 2341 2346")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(BharatAadhaar.parse(compact("2341 2341 2346")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(BharatAadhaar.parse(value).value).toBe(compact(value));
        } else {
            expect(() => BharatAadhaar.parse(value)).toThrow(IdentifierError);
            try {
                BharatAadhaar.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(BharatAadhaar.tryParse(value)).toBeUndefined();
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
        const example = [..."2341 2341 2346"];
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
        expect(() => validate("\ud800" + "2341 2341 2346")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§341 2341 2346");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => BharatAadhaar.parse("§341 2341 2346")).toThrow(IdentifierError);
        try {
            BharatAadhaar.parse("§341 2341 2346");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(BharatAadhaar.tryParse("§341 2341 2346")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => BharatAadhaar.parse(undefined as unknown as string)).toThrow(/^BharatAadhaar\.parse:/);
        expect(() => BharatAadhaar.tryParse(undefined as unknown as string)).toThrow(/^BharatAadhaar\.tryParse:/);
    });
});

describe("@publicprojects/bharat-aadhaar-with-typescript: scheme-specific cases", () => {
    test("rejects a leading one and a wrong check", () => {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        expect(validate("1341 2341 2346")).toEqual({ valid: false, error: "Structure" });
        // The example number with its last digit changed fails the Verhoeff check.
        expect(validate("2341 2341 2345")).toEqual({ valid: false, error: "Checksum" });
    });
});
