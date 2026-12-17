import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, UgandaNationalIdentificationNumber, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["CM90123456ABCD", { valid: true }],
    ["CM90123456ABC", { valid: false, error: "Length" }],
    ["C190123456ABCD", { valid: false, error: "Structure" }],
    ["CM9012345AABCD", { valid: false, error: "Structure" }],
    ["CF85012345678X", { valid: true }],
    ["§M90123456ABCD", { valid: false, error: "Characters" }],
];

describe("@publicprojects/uganda-national-identification-number-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("CM90123456ABCD"), { valid: true });
        assert.equal(isValid("CM90123456ABCD"), true);
        const id = UgandaNationalIdentificationNumber.parse("CM90123456ABCD");
        assert.equal(id.value, compact("CM90123456ABCD"));
        assert.equal(id.value, "CM90123456ABCD");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(UgandaNationalIdentificationNumber.tryParse("CM90123456ABCD")?.equals(id), true);
        assert.equal(UgandaNationalIdentificationNumber.parse(compact("CM90123456ABCD")).equals(id), true);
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
                assert.equal(UgandaNationalIdentificationNumber.parse(value).value, compact(value));
            } else {
                assert.throws(() => UgandaNationalIdentificationNumber.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(UgandaNationalIdentificationNumber.tryParse(value), undefined);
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
        const example = [..."CM90123456ABCD"];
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
        assert.doesNotThrow(() => validate("\ud800" + "CM90123456ABCD"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§M90123456ABCD"), { valid: false, error: "Characters" });
        assert.throws(() => UgandaNationalIdentificationNumber.parse("§M90123456ABCD"), IdentifierError);
        try {
            UgandaNationalIdentificationNumber.parse("§M90123456ABCD");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(UgandaNationalIdentificationNumber.tryParse("§M90123456ABCD"), undefined);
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
        assert.throws(() => UgandaNationalIdentificationNumber.parse(undefined), { name: "TypeError", message: /^UgandaNationalIdentificationNumber\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => UgandaNationalIdentificationNumber.tryParse(undefined), { name: "TypeError", message: /^UgandaNationalIdentificationNumber\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new UgandaNationalIdentificationNumber(Symbol("UgandaNationalIdentificationNumber"), "CM90123456ABCD"), TypeError);
    });
});

describe("@publicprojects/uganda-national-identification-number-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("CM90123456ABC"), { valid: false, error: "Length" });
        assert.deepEqual(validate("C190123456ABCD"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("CM9012345AABCD"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("CF85012345678X"), { valid: true });
    });
});
