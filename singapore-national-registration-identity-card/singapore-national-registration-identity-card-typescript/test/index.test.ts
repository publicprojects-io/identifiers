import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, SingaporeNationalRegistrationIdentityCard, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["S1234567D", { valid: true }],
    ["T1234567J", { valid: true }],
    ["F1234567N", { valid: true }],
    ["G1234567X", { valid: true }],
    ["S1234567", { valid: false, error: "Length" }],
    ["01234567D", { valid: false, error: "Structure" }],
    ["F1234567D", { valid: false, error: "Checksum" }],
    ["§1234567D", { valid: false, error: "Characters" }],
];

describe("@publicprojects/singapore-national-registration-identity-card-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("S1234567D")).toEqual({ valid: true });
        expect(isValid("S1234567D")).toBe(true);
        const id = SingaporeNationalRegistrationIdentityCard.parse("S1234567D");
        expect(id.value).toBe(compact("S1234567D"));
        expect(id.value).toBe("S1234567D");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(SingaporeNationalRegistrationIdentityCard.tryParse("S1234567D")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(SingaporeNationalRegistrationIdentityCard.parse(compact("S1234567D")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(SingaporeNationalRegistrationIdentityCard.parse(value).value).toBe(compact(value));
        } else {
            expect(() => SingaporeNationalRegistrationIdentityCard.parse(value)).toThrow(IdentifierError);
            try {
                SingaporeNationalRegistrationIdentityCard.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(SingaporeNationalRegistrationIdentityCard.tryParse(value)).toBeUndefined();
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
        const example = [..."S1234567D"];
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
        expect(() => validate("\ud800" + "S1234567D")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§1234567D");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => SingaporeNationalRegistrationIdentityCard.parse("§1234567D")).toThrow(IdentifierError);
        try {
            SingaporeNationalRegistrationIdentityCard.parse("§1234567D");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(SingaporeNationalRegistrationIdentityCard.tryParse("§1234567D")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => SingaporeNationalRegistrationIdentityCard.parse(undefined as unknown as string)).toThrow(/^SingaporeNationalRegistrationIdentityCard\.parse:/);
        expect(() => SingaporeNationalRegistrationIdentityCard.tryParse(undefined as unknown as string)).toThrow(/^SingaporeNationalRegistrationIdentityCard\.tryParse:/);
    });
});

describe("@publicprojects/singapore-national-registration-identity-card-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("S1234567")).toEqual({ valid: false, error: "Length" });
        expect(validate("01234567D")).toEqual({ valid: false, error: "Structure" });
        expect(validate("F1234567D")).toEqual({ valid: false, error: "Checksum" });
    });
});
