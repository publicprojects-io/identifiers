import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, SverigePersonnummer, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["811218-9876", { valid: true }],
    ["811228-9874", { valid: true }],
    ["19811228-9874", { valid: true }],
    ["198112289874", { valid: true }],
    ["198102909874", { valid: false, error: "Date" }],
    ["811228-9875", { valid: false, error: "Checksum" }],
    ["19810230-9874", { valid: false, error: "Date" }],
    ["811228-987", { valid: false, error: "Length" }],
    ["81122x-9874", { valid: false, error: "Characters" }],
    ["811218+9876", { valid: true }],
    ["811278-9873", { valid: true }],
    ["20000229-2399", { valid: true }],
    ["19000229-2399", { valid: false, error: "Date" }],
    ["19811218-9877", { valid: false, error: "Checksum" }],
    ["§11218-9876", { valid: false, error: "Characters" }],
];

describe("@publicprojects/sverige-personnummer-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("811218-9876"), { valid: true });
        assert.equal(isValid("811218-9876"), true);
        const id = SverigePersonnummer.parse("811218-9876");
        assert.equal(id.value, compact("811218-9876"));
        assert.equal(id.value, "8112189876");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(SverigePersonnummer.tryParse("811218-9876")?.equals(id), true);
        assert.equal(SverigePersonnummer.parse(compact("811218-9876")).equals(id), true);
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
                assert.equal(SverigePersonnummer.parse(value).value, compact(value));
            } else {
                assert.throws(() => SverigePersonnummer.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(SverigePersonnummer.tryParse(value), undefined);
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
        const example = [..."811218-9876"];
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
        assert.doesNotThrow(() => validate("\ud800" + "811218-9876"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§11218-9876"), { valid: false, error: "Characters" });
        assert.throws(() => SverigePersonnummer.parse("§11218-9876"), IdentifierError);
        try {
            SverigePersonnummer.parse("§11218-9876");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(SverigePersonnummer.tryParse("§11218-9876"), undefined);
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
        assert.throws(() => SverigePersonnummer.parse(undefined), { name: "TypeError", message: /^SverigePersonnummer\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => SverigePersonnummer.tryParse(undefined), { name: "TypeError", message: /^SverigePersonnummer\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new SverigePersonnummer(Symbol("SverigePersonnummer"), "811218-9876"), TypeError);
    });
});

describe("@publicprojects/sverige-personnummer-with-javascript: scheme-specific cases", () => {
    test("checks plus coordination and leap years", () => {
        assert.deepEqual(validate("811218+9876"), { valid: true });
        assert.deepEqual(validate("811278-9873"), { valid: true });
        assert.deepEqual(validate("20000229-2399"), { valid: true });
        assert.deepEqual(validate("19000229-2399"), { valid: false, error: "Date" });
        assert.deepEqual(validate("19811218-9877"), { valid: false, error: "Checksum" });
    });
});
