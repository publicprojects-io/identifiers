import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { BharatPermanentAccountNumber, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["ABCPE1234F", { valid: true }],
    ["ABCPE1234", { valid: false, error: "Length" }],
    ["ABCPE12345", { valid: false, error: "Structure" }],
    ["ABCXE1234F", { valid: false, error: "Structure" }],
    ["ABCPE0000F", { valid: false, error: "Structure" }],
    ["ABCCE1234F", { valid: true }],
    ["§BCPE1234F", { valid: false, error: "Characters" }],
];

describe("@publicprojects/bharat-permanent-account-number-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("ABCPE1234F"), { valid: true });
        assert.equal(isValid("ABCPE1234F"), true);
        const id = BharatPermanentAccountNumber.parse("ABCPE1234F");
        assert.equal(id.value, compact("ABCPE1234F"));
        assert.equal(id.value, "ABCPE1234F");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(BharatPermanentAccountNumber.tryParse("ABCPE1234F")?.equals(id), true);
        assert.equal(BharatPermanentAccountNumber.parse(compact("ABCPE1234F")).equals(id), true);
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
                assert.equal(BharatPermanentAccountNumber.parse(value).value, compact(value));
            } else {
                assert.throws(() => BharatPermanentAccountNumber.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(BharatPermanentAccountNumber.tryParse(value), undefined);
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
        const example = [..."ABCPE1234F"];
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
        assert.doesNotThrow(() => validate("\ud800" + "ABCPE1234F"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§BCPE1234F"), { valid: false, error: "Characters" });
        assert.throws(() => BharatPermanentAccountNumber.parse("§BCPE1234F"), IdentifierError);
        try {
            BharatPermanentAccountNumber.parse("§BCPE1234F");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(BharatPermanentAccountNumber.tryParse("§BCPE1234F"), undefined);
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
        assert.throws(() => BharatPermanentAccountNumber.parse(undefined), { name: "TypeError", message: /^BharatPermanentAccountNumber\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => BharatPermanentAccountNumber.tryParse(undefined), { name: "TypeError", message: /^BharatPermanentAccountNumber\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new BharatPermanentAccountNumber(Symbol("BharatPermanentAccountNumber"), "ABCPE1234F"), TypeError);
    });
});

describe("@publicprojects/bharat-permanent-account-number-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("ABCPE1234"), { valid: false, error: "Length" });
        assert.deepEqual(validate("ABCPE12345"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("ABCXE1234F"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("ABCPE0000F"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("ABCCE1234F"), { valid: true });
    });
});
