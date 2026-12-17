import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { BelgiqueNumeroDeRegistreNational, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["85.07.30-033.28", { valid: true }],
    ["85.07.30-033.29", { valid: false, error: "Checksum" }],
    ["85.19.30-033.28", { valid: false, error: "Date" }],
    ["85.07.32-033.28", { valid: false, error: "Date" }],
    ["85.07.30-000.28", { valid: false, error: "Structure" }],
    ["85.07.30-033.2", { valid: false, error: "Length" }],
    ["85.07.30-033.2x", { valid: false, error: "Characters" }],
    ["20.01.01-001.37", { valid: true }],
    ["00.01.01-001.05", { valid: true }],
    ["85.27.30-033.71", { valid: true }],
    ["85.47.30-033.17", { valid: true }],
    ["85.00.00-001.38", { valid: true }],
    ["85.13.01-001.00", { valid: false, error: "Date" }],
    ["85.07.30-000.61", { valid: false, error: "Structure" }],
    ["§5.07.30-033.28", { valid: false, error: "Characters" }],
];

describe("@publicprojects/belgique-numero-de-registre-national-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("85.07.30-033.28"), { valid: true });
        assert.equal(isValid("85.07.30-033.28"), true);
        const id = BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28");
        assert.equal(id.value, compact("85.07.30-033.28"));
        assert.equal(id.value, "85073003328");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(BelgiqueNumeroDeRegistreNational.tryParse("85.07.30-033.28")?.equals(id), true);
        assert.equal(BelgiqueNumeroDeRegistreNational.parse(compact("85.07.30-033.28")).equals(id), true);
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
                assert.equal(BelgiqueNumeroDeRegistreNational.parse(value).value, compact(value));
            } else {
                assert.throws(() => BelgiqueNumeroDeRegistreNational.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(BelgiqueNumeroDeRegistreNational.tryParse(value), undefined);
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
        const example = [..."85.07.30-033.28"];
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
        assert.doesNotThrow(() => validate("\ud800" + "85.07.30-033.28"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§5.07.30-033.28"), { valid: false, error: "Characters" });
        assert.throws(() => BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28"), IdentifierError);
        try {
            BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(BelgiqueNumeroDeRegistreNational.tryParse("§5.07.30-033.28"), undefined);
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
        assert.throws(() => BelgiqueNumeroDeRegistreNational.parse(undefined), { name: "TypeError", message: /^BelgiqueNumeroDeRegistreNational\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => BelgiqueNumeroDeRegistreNational.tryParse(undefined), { name: "TypeError", message: /^BelgiqueNumeroDeRegistreNational\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new BelgiqueNumeroDeRegistreNational(Symbol("BelgiqueNumeroDeRegistreNational"), "85.07.30-033.28"), TypeError);
    });
});

describe("@publicprojects/belgique-numero-de-registre-national-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("20.01.01-001.37"), { valid: true });
    });

    test("checks century bis months and serial", () => {
        assert.deepEqual(validate("00.01.01-001.05"), { valid: true });
        assert.deepEqual(validate("85.27.30-033.71"), { valid: true });
        assert.deepEqual(validate("85.47.30-033.17"), { valid: true });
        assert.deepEqual(validate("85.00.00-001.38"), { valid: true });
        assert.deepEqual(validate("85.13.01-001.00"), { valid: false, error: "Date" });
        assert.deepEqual(validate("85.07.30-000.61"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("85.07.30-033.29"), { valid: false, error: "Checksum" });
    });
});
