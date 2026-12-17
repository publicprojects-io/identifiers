import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { BharatAadhaar, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["2341 2341 2346", { valid: true }],
    ["2345678901", { valid: false, error: "Length" }],
    ["23456789012x", { valid: false, error: "Characters" }],
    ["1341 2341 2346", { valid: false, error: "Structure" }],
    ["2341 2341 2345", { valid: false, error: "Checksum" }],
    ["§341 2341 2346", { valid: false, error: "Characters" }],
];

describe("@publicprojects/bharat-aadhaar-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("2341 2341 2346"), { valid: true });
        assert.equal(isValid("2341 2341 2346"), true);
        const id = BharatAadhaar.parse("2341 2341 2346");
        assert.equal(id.value, compact("2341 2341 2346"));
        assert.equal(id.value, "234123412346");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(BharatAadhaar.tryParse("2341 2341 2346")?.equals(id), true);
        assert.equal(BharatAadhaar.parse(compact("2341 2341 2346")).equals(id), true);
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
                assert.equal(BharatAadhaar.parse(value).value, compact(value));
            } else {
                assert.throws(() => BharatAadhaar.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(BharatAadhaar.tryParse(value), undefined);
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
        const example = [..."2341 2341 2346"];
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
        assert.doesNotThrow(() => validate("\ud800" + "2341 2341 2346"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§341 2341 2346"), { valid: false, error: "Characters" });
        assert.throws(() => BharatAadhaar.parse("§341 2341 2346"), IdentifierError);
        try {
            BharatAadhaar.parse("§341 2341 2346");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(BharatAadhaar.tryParse("§341 2341 2346"), undefined);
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
        assert.throws(() => BharatAadhaar.parse(undefined), { name: "TypeError", message: /^BharatAadhaar\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => BharatAadhaar.tryParse(undefined), { name: "TypeError", message: /^BharatAadhaar\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new BharatAadhaar(Symbol("BharatAadhaar"), "2341 2341 2346"), TypeError);
    });
});

describe("@publicprojects/bharat-aadhaar-with-javascript: scheme-specific cases", () => {
    test("rejects a leading one and a wrong check", () => {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        assert.deepEqual(validate("1341 2341 2346"), { valid: false, error: "Structure" });
        // The example number with its last digit changed fails the Verhoeff check.
        assert.deepEqual(validate("2341 2341 2345"), { valid: false, error: "Checksum" });
    });
});
