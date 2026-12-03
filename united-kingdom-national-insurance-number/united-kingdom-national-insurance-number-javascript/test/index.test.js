import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, UnitedKingdomNationalInsuranceNumber, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["AB 12 34 56 C", { valid: true }],
    ["JG103759A", { valid: true }],
    ["DA123456C", { valid: false, error: "Structure" }],
    ["AO123456C", { valid: false, error: "Structure" }],
    ["BG123456C", { valid: false, error: "Structure" }],
    ["ZZ123456C", { valid: false, error: "Structure" }],
    ["AB123456E", { valid: false, error: "Structure" }],
    ["AB12345C", { valid: false, error: "Length" }],
    ["AB123456A", { valid: true }],
    ["§B 12 34 56 C", { valid: false, error: "Characters" }],
];

describe("@publicprojects/united-kingdom-national-insurance-number-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("AB 12 34 56 C"), { valid: true });
        assert.equal(isValid("AB 12 34 56 C"), true);
        const id = UnitedKingdomNationalInsuranceNumber.parse("AB 12 34 56 C");
        assert.equal(id.value, compact("AB 12 34 56 C"));
        assert.equal(id.value, "AB123456C");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(UnitedKingdomNationalInsuranceNumber.tryParse("AB 12 34 56 C")?.equals(id), true);
        assert.equal(UnitedKingdomNationalInsuranceNumber.parse(compact("AB 12 34 56 C")).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({}), false);
    });

    for (const [value, expected] of WORKED) {
        test(`worked example ${JSON.stringify(value)}`, () => {
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {
                assert.equal(UnitedKingdomNationalInsuranceNumber.parse(value).value, compact(value));
            } else {
                assert.throws(() => UnitedKingdomNationalInsuranceNumber.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(UnitedKingdomNationalInsuranceNumber.tryParse(value), undefined);
            }
        });
    }

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."AB 12 34 56 C"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }
        }
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\ud800" + "AB 12 34 56 C"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§B 12 34 56 C"), { valid: false, error: "Characters" });
        assert.throws(() => UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C"), IdentifierError);
        try {
            UnitedKingdomNationalInsuranceNumber.parse("§B 12 34 56 C");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(UnitedKingdomNationalInsuranceNumber.tryParse("§B 12 34 56 C"), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    });

    test("a value that is not a string is a programming error", () => {
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), { name: "TypeError", message: /^validate:/ });
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), { name: "TypeError", message: /^isValid:/ });
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), { name: "TypeError", message: /^compact:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => UnitedKingdomNationalInsuranceNumber.parse(undefined), { name: "TypeError", message: /^UnitedKingdomNationalInsuranceNumber\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => UnitedKingdomNationalInsuranceNumber.tryParse(undefined), { name: "TypeError", message: /^UnitedKingdomNationalInsuranceNumber\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new UnitedKingdomNationalInsuranceNumber(Symbol("UnitedKingdomNationalInsuranceNumber"), "AB 12 34 56 C"), TypeError);
    });
});

describe("@publicprojects/united-kingdom-national-insurance-number-with-javascript: scheme-specific cases", () => {
    test("covers prose example", () => {
        assert.deepEqual(validate("AB123456A"), { valid: true });
    });
});
