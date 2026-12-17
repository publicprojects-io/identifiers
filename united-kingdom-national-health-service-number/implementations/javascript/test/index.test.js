import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, UnitedKingdomNationalHealthServiceNumber, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["943 476 5919", { valid: true }],
    ["9434765919", { valid: true }],
    ["943 476 5900", { valid: true }],
    ["999 999 9999", { valid: true }],
    ["943 476 5918", { valid: false, error: "Checksum" }],
    ["943 476 5960", { valid: false, error: "Checksum" }],
    ["943 476 591", { valid: false, error: "Length" }],
    ["943 476 59190", { valid: false, error: "Length" }],
    ["943 476 591X", { valid: false, error: "Characters" }],
    ["", { valid: false, error: "Characters" }],
    ["9434765080", { valid: true }],
    ["9434765030", { valid: false, error: "Checksum" }],
    ["9434765918", { valid: false, error: "Checksum" }],
    ["§43 476 5919", { valid: false, error: "Characters" }],
];

describe("@publicprojects/united-kingdom-national-health-service-number-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("943 476 5919"), { valid: true });
        assert.equal(isValid("943 476 5919"), true);
        const id = UnitedKingdomNationalHealthServiceNumber.parse("943 476 5919");
        assert.equal(id.value, compact("943 476 5919"));
        assert.equal(id.value, "9434765919");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(UnitedKingdomNationalHealthServiceNumber.tryParse("943 476 5919")?.equals(id), true);
        assert.equal(UnitedKingdomNationalHealthServiceNumber.parse(compact("943 476 5919")).equals(id), true);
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
                assert.equal(UnitedKingdomNationalHealthServiceNumber.parse(value).value, compact(value));
            } else {
                assert.throws(() => UnitedKingdomNationalHealthServiceNumber.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(UnitedKingdomNationalHealthServiceNumber.tryParse(value), undefined);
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
        const example = [..."943 476 5919"];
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
        assert.doesNotThrow(() => validate("\ud800" + "943 476 5919"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§43 476 5919"), { valid: false, error: "Characters" });
        assert.throws(() => UnitedKingdomNationalHealthServiceNumber.parse("§43 476 5919"), IdentifierError);
        try {
            UnitedKingdomNationalHealthServiceNumber.parse("§43 476 5919");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(UnitedKingdomNationalHealthServiceNumber.tryParse("§43 476 5919"), undefined);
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
        assert.throws(() => UnitedKingdomNationalHealthServiceNumber.parse(undefined), { name: "TypeError", message: /^UnitedKingdomNationalHealthServiceNumber\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => UnitedKingdomNationalHealthServiceNumber.tryParse(undefined), { name: "TypeError", message: /^UnitedKingdomNationalHealthServiceNumber\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new UnitedKingdomNationalHealthServiceNumber(Symbol("UnitedKingdomNationalHealthServiceNumber"), "943 476 5919"), TypeError);
    });
});

describe("@publicprojects/united-kingdom-national-health-service-number-with-javascript: scheme-specific cases", () => {
    test("checks modulus11 and unissued ten", () => {
        assert.deepEqual(validate("9434765080"), { valid: true });
        assert.deepEqual(validate("9434765030"), { valid: false, error: "Checksum" });
        assert.deepEqual(validate("9434765918"), { valid: false, error: "Checksum" });
    });
});
