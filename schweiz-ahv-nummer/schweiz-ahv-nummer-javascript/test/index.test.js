import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, SchweizAhvNummer, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["756.9217.0769.85", { valid: true }],
    ["756.9217.0769.84", { valid: false, error: "Checksum" }],
    ["757.9217.0769.85", { valid: false, error: "Structure" }],
    ["756.9217.0769.8", { valid: false, error: "Length" }],
    ["756.9217.0769.8x", { valid: false, error: "Characters" }],
    ["756.9217.0706.00", { valid: true }],
    ["755.9217.0769.85", { valid: false, error: "Structure" }],
    ["§56.9217.0769.85", { valid: false, error: "Characters" }],
];

describe("@publicprojects/schweiz-ahv-nummer-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("756.9217.0769.85"), { valid: true });
        assert.equal(isValid("756.9217.0769.85"), true);
        const id = SchweizAhvNummer.parse("756.9217.0769.85");
        assert.equal(id.value, compact("756.9217.0769.85"));
        assert.equal(id.value, "7569217076985");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(SchweizAhvNummer.tryParse("756.9217.0769.85")?.equals(id), true);
        assert.equal(SchweizAhvNummer.parse(compact("756.9217.0769.85")).equals(id), true);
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
                assert.equal(SchweizAhvNummer.parse(value).value, compact(value));
            } else {
                assert.throws(() => SchweizAhvNummer.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(SchweizAhvNummer.tryParse(value), undefined);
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
        const example = [..."756.9217.0769.85"];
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
        assert.doesNotThrow(() => validate("\ud800" + "756.9217.0769.85"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§56.9217.0769.85"), { valid: false, error: "Characters" });
        assert.throws(() => SchweizAhvNummer.parse("§56.9217.0769.85"), IdentifierError);
        try {
            SchweizAhvNummer.parse("§56.9217.0769.85");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(SchweizAhvNummer.tryParse("§56.9217.0769.85"), undefined);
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
        assert.throws(() => SchweizAhvNummer.parse(undefined), { name: "TypeError", message: /^SchweizAhvNummer\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => SchweizAhvNummer.tryParse(undefined), { name: "TypeError", message: /^SchweizAhvNummer\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new SchweizAhvNummer(Symbol("SchweizAhvNummer"), "756.9217.0769.85"), TypeError);
    });
});

describe("@publicprojects/schweiz-ahv-nummer-with-javascript: scheme-specific cases", () => {
    test("checks country prefix and ean13", () => {
        assert.deepEqual(validate("756.9217.0706.00"), { valid: true });
        assert.deepEqual(validate("755.9217.0769.85"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("756.9217.0769.84"), { valid: false, error: "Checksum" });
    });
});
