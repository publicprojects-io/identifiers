import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, LatvijaPersonasKods, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["161175-19997", { valid: true }],
    ["32123456789", { valid: true }],
    ["161175-19998", { valid: false, error: "Checksum" }],
    ["311175-19997", { valid: false, error: "Date" }],
    ["161175-39997", { valid: false, error: "Structure" }],
    ["161175-1999", { valid: false, error: "Length" }],
    ["161175-1999x", { valid: false, error: "Characters" }],
    ["32009999999", { valid: true }],
    ["290200-20017", { valid: true }],
    ["290200-00017", { valid: false, error: "Date" }],
    ["§61175-19997", { valid: false, error: "Characters" }],
];

describe("@publicprojects/latvija-personas-kods-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("161175-19997"), { valid: true });
        assert.equal(isValid("161175-19997"), true);
        const id = LatvijaPersonasKods.parse("161175-19997");
        assert.equal(id.value, compact("161175-19997"));
        assert.equal(id.value, "16117519997");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(LatvijaPersonasKods.tryParse("161175-19997")?.equals(id), true);
        assert.equal(LatvijaPersonasKods.parse(compact("161175-19997")).equals(id), true);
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
                assert.equal(LatvijaPersonasKods.parse(value).value, compact(value));
            } else {
                assert.throws(() => LatvijaPersonasKods.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(LatvijaPersonasKods.tryParse(value), undefined);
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
        const example = [..."161175-19997"];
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
        assert.doesNotThrow(() => validate("\ud800" + "161175-19997"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§61175-19997"), { valid: false, error: "Characters" });
        assert.throws(() => LatvijaPersonasKods.parse("§61175-19997"), IdentifierError);
        try {
            LatvijaPersonasKods.parse("§61175-19997");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(LatvijaPersonasKods.tryParse("§61175-19997"), undefined);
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
        assert.throws(() => LatvijaPersonasKods.parse(undefined), { name: "TypeError", message: /^LatvijaPersonasKods\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => LatvijaPersonasKods.tryParse(undefined), { name: "TypeError", message: /^LatvijaPersonasKods\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new LatvijaPersonasKods(Symbol("LatvijaPersonasKods"), "161175-19997"), TypeError);
    });
});

describe("@publicprojects/latvija-personas-kods-with-javascript: scheme-specific cases", () => {
    test("checks modern prefix and legacy century", () => {
        assert.deepEqual(validate("32009999999"), { valid: true });
        assert.deepEqual(validate("290200-20017"), { valid: true });
        assert.deepEqual(validate("290200-00017"), { valid: false, error: "Date" });
        assert.deepEqual(validate("161175-39997"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("161175-19998"), { valid: false, error: "Checksum" });
    });
});
