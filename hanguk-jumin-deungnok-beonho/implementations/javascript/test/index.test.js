import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, HangukJuminDeungnokBeonho, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["800101-1234567", { valid: true }],
    ["000229-3000000", { valid: true }],
    ["000229-1000000", { valid: false, error: "Date" }],
    ["800101123456", { valid: false, error: "Length" }],
    ["§00101-1234567", { valid: false, error: "Characters" }],
];

describe("@publicprojects/hanguk-jumin-deungnok-beonho-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("800101-1234567"), { valid: true });
        assert.equal(isValid("800101-1234567"), true);
        const id = HangukJuminDeungnokBeonho.parse("800101-1234567");
        assert.equal(id.value, compact("800101-1234567"));
        assert.equal(id.value, "8001011234567");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(HangukJuminDeungnokBeonho.tryParse("800101-1234567")?.equals(id), true);
        assert.equal(HangukJuminDeungnokBeonho.parse(compact("800101-1234567")).equals(id), true);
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
                assert.equal(HangukJuminDeungnokBeonho.parse(value).value, compact(value));
            } else {
                assert.throws(() => HangukJuminDeungnokBeonho.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(HangukJuminDeungnokBeonho.tryParse(value), undefined);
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
        const example = [..."800101-1234567"];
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
        assert.doesNotThrow(() => validate("\ud800" + "800101-1234567"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§00101-1234567"), { valid: false, error: "Characters" });
        assert.throws(() => HangukJuminDeungnokBeonho.parse("§00101-1234567"), IdentifierError);
        try {
            HangukJuminDeungnokBeonho.parse("§00101-1234567");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(HangukJuminDeungnokBeonho.tryParse("§00101-1234567"), undefined);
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
        assert.throws(() => HangukJuminDeungnokBeonho.parse(undefined), { name: "TypeError", message: /^HangukJuminDeungnokBeonho\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => HangukJuminDeungnokBeonho.tryParse(undefined), { name: "TypeError", message: /^HangukJuminDeungnokBeonho\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new HangukJuminDeungnokBeonho(Symbol("HangukJuminDeungnokBeonho"), "800101-1234567"), TypeError);
    });
});

describe("@publicprojects/hanguk-jumin-deungnok-beonho-with-javascript: scheme-specific cases", () => {
    test("uses the century digit", () => {
        // Century digit 3 means 2000, a leap year, so 29 February exists.
        assert.deepEqual(validate("000229-3000000"), { valid: true });
        // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
        assert.deepEqual(validate("000229-1000000"), { valid: false, error: "Date" });
    });

    test("covers worked cases", () => {
        assert.deepEqual(validate("800101123456"), { valid: false, error: "Length" });
    });
});
