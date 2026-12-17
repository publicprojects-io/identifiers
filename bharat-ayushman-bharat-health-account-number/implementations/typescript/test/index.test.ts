import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, BharatAyushmanBharatHealthAccountNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["12-3456-7890-1234", { valid: true }],
    ["1234567890123", { valid: false, error: "Length" }],
    ["§2-3456-7890-1234", { valid: false, error: "Characters" }],
];

describe("@publicprojects/bharat-ayushman-bharat-health-account-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("12-3456-7890-1234")).toEqual({ valid: true });
        expect(isValid("12-3456-7890-1234")).toBe(true);
        const id = BharatAyushmanBharatHealthAccountNumber.parse("12-3456-7890-1234");
        expect(id.value).toBe(compact("12-3456-7890-1234"));
        expect(id.value).toBe("12345678901234");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(BharatAyushmanBharatHealthAccountNumber.tryParse("12-3456-7890-1234")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(BharatAyushmanBharatHealthAccountNumber.parse(compact("12-3456-7890-1234")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(BharatAyushmanBharatHealthAccountNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => BharatAyushmanBharatHealthAccountNumber.parse(value)).toThrow(IdentifierError);
            try {
                BharatAyushmanBharatHealthAccountNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(BharatAyushmanBharatHealthAccountNumber.tryParse(value)).toBeUndefined();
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
        const example = [..."12-3456-7890-1234"];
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
        expect(() => validate("\ud800" + "12-3456-7890-1234")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§2-3456-7890-1234");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => BharatAyushmanBharatHealthAccountNumber.parse("§2-3456-7890-1234")).toThrow(IdentifierError);
        try {
            BharatAyushmanBharatHealthAccountNumber.parse("§2-3456-7890-1234");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(BharatAyushmanBharatHealthAccountNumber.tryParse("§2-3456-7890-1234")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => BharatAyushmanBharatHealthAccountNumber.parse(undefined as unknown as string)).toThrow(/^BharatAyushmanBharatHealthAccountNumber\.parse:/);
        expect(() => BharatAyushmanBharatHealthAccountNumber.tryParse(undefined as unknown as string)).toThrow(/^BharatAyushmanBharatHealthAccountNumber\.tryParse:/);
    });
});

describe("@publicprojects/bharat-ayushman-bharat-health-account-number-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("1234567890123")).toEqual({ valid: false, error: "Length" });
    });
});
