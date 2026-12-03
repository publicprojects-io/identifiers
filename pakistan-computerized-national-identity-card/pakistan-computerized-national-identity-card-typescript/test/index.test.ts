import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, PakistanComputerizedNationalIdentityCard, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["35202-1234567-1", { valid: true }],
    ["352021234567", { valid: false, error: "Length" }],
    ["0520212345671", { valid: false, error: "Structure" }],
    ["§5202-1234567-1", { valid: false, error: "Characters" }],
];

describe("@publicprojects/pakistan-computerized-national-identity-card-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("35202-1234567-1")).toEqual({ valid: true });
        expect(isValid("35202-1234567-1")).toBe(true);
        const id = PakistanComputerizedNationalIdentityCard.parse("35202-1234567-1");
        expect(id.value).toBe(compact("35202-1234567-1"));
        expect(id.value).toBe("3520212345671");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(PakistanComputerizedNationalIdentityCard.tryParse("35202-1234567-1")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(PakistanComputerizedNationalIdentityCard.parse(compact("35202-1234567-1")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(PakistanComputerizedNationalIdentityCard.parse(value).value).toBe(compact(value));
        } else {
            expect(() => PakistanComputerizedNationalIdentityCard.parse(value)).toThrow(IdentifierError);
            try {
                PakistanComputerizedNationalIdentityCard.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(PakistanComputerizedNationalIdentityCard.tryParse(value)).toBeUndefined();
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
        const example = [..."35202-1234567-1"];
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
        expect(() => validate("\ud800" + "35202-1234567-1")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§5202-1234567-1");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => PakistanComputerizedNationalIdentityCard.parse("§5202-1234567-1")).toThrow(IdentifierError);
        try {
            PakistanComputerizedNationalIdentityCard.parse("§5202-1234567-1");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(PakistanComputerizedNationalIdentityCard.tryParse("§5202-1234567-1")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => PakistanComputerizedNationalIdentityCard.parse(undefined as unknown as string)).toThrow(/^PakistanComputerizedNationalIdentityCard\.parse:/);
        expect(() => PakistanComputerizedNationalIdentityCard.tryParse(undefined as unknown as string)).toThrow(/^PakistanComputerizedNationalIdentityCard\.tryParse:/);
    });
});

describe("@publicprojects/pakistan-computerized-national-identity-card-with-typescript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        expect(validate("352021234567")).toEqual({ valid: false, error: "Length" });
        expect(validate("0520212345671")).toEqual({ valid: false, error: "Structure" });
    });
});
