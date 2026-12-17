import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, OsterreichSozialversicherungsnummer, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["1237 010180", { valid: true }],
    ["1238 010180", { valid: false, error: "Checksum" }],
    ["1237 320180", { valid: false, error: "Date" }],
    ["1237 01018", { valid: false, error: "Length" }],
    ["0237010180", { valid: false, error: "Structure" }],
    ["§237 010180", { valid: false, error: "Characters" }],
];

describe("@publicprojects/osterreich-sozialversicherungsnummer-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("1237 010180"), { valid: true });
        assert.equal(isValid("1237 010180"), true);
        const id = OsterreichSozialversicherungsnummer.parse("1237 010180");
        assert.equal(id.value, compact("1237 010180"));
        assert.equal(id.value, "1237010180");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(OsterreichSozialversicherungsnummer.tryParse("1237 010180")?.equals(id), true);
        assert.equal(OsterreichSozialversicherungsnummer.parse(compact("1237 010180")).equals(id), true);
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
                assert.equal(OsterreichSozialversicherungsnummer.parse(value).value, compact(value));
            } else {
                assert.throws(() => OsterreichSozialversicherungsnummer.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(OsterreichSozialversicherungsnummer.tryParse(value), undefined);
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
        const example = [..."1237 010180"];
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
        assert.doesNotThrow(() => validate("\ud800" + "1237 010180"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§237 010180"), { valid: false, error: "Characters" });
        assert.throws(() => OsterreichSozialversicherungsnummer.parse("§237 010180"), IdentifierError);
        try {
            OsterreichSozialversicherungsnummer.parse("§237 010180");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(OsterreichSozialversicherungsnummer.tryParse("§237 010180"), undefined);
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
        assert.throws(() => OsterreichSozialversicherungsnummer.parse(undefined), { name: "TypeError", message: /^OsterreichSozialversicherungsnummer\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => OsterreichSozialversicherungsnummer.tryParse(undefined), { name: "TypeError", message: /^OsterreichSozialversicherungsnummer\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new OsterreichSozialversicherungsnummer(Symbol("OsterreichSozialversicherungsnummer"), "1237 010180"), TypeError);
    });
});

describe("@publicprojects/osterreich-sozialversicherungsnummer-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("0237010180"), { valid: false, error: "Structure" });
    });
});
