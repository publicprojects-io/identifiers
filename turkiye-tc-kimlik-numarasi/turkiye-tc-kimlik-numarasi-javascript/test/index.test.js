import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, TurkiyeTcKimlikNumarasi, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["10000000146", { valid: true }],
    ["1234567890", { valid: false, error: "Length" }],
    ["1234567890x", { valid: false, error: "Characters" }],
    ["00000000146", { valid: false, error: "Structure" }],
    ["20000000146", { valid: false, error: "Checksum" }],
    ["§0000000146", { valid: false, error: "Characters" }],
];

describe("@publicprojects/turkiye-tc-kimlik-numarasi-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("10000000146"), { valid: true });
        assert.equal(isValid("10000000146"), true);
        const id = TurkiyeTcKimlikNumarasi.parse("10000000146");
        assert.equal(id.value, compact("10000000146"));
        assert.equal(id.value, "10000000146");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(TurkiyeTcKimlikNumarasi.tryParse("10000000146")?.equals(id), true);
        assert.equal(TurkiyeTcKimlikNumarasi.parse(compact("10000000146")).equals(id), true);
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
                assert.equal(TurkiyeTcKimlikNumarasi.parse(value).value, compact(value));
            } else {
                assert.throws(() => TurkiyeTcKimlikNumarasi.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(TurkiyeTcKimlikNumarasi.tryParse(value), undefined);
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
        const example = [..."10000000146"];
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
        assert.doesNotThrow(() => validate("\ud800" + "10000000146"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§0000000146"), { valid: false, error: "Characters" });
        assert.throws(() => TurkiyeTcKimlikNumarasi.parse("§0000000146"), IdentifierError);
        try {
            TurkiyeTcKimlikNumarasi.parse("§0000000146");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(TurkiyeTcKimlikNumarasi.tryParse("§0000000146"), undefined);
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
        assert.throws(() => TurkiyeTcKimlikNumarasi.parse(undefined), { name: "TypeError", message: /^TurkiyeTcKimlikNumarasi\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => TurkiyeTcKimlikNumarasi.tryParse(undefined), { name: "TypeError", message: /^TurkiyeTcKimlikNumarasi\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new TurkiyeTcKimlikNumarasi(Symbol("TurkiyeTcKimlikNumarasi"), "10000000146"), TypeError);
    });
});

describe("@publicprojects/turkiye-tc-kimlik-numarasi-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("00000000146"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("20000000146"), { valid: false, error: "Checksum" });
    });
});
