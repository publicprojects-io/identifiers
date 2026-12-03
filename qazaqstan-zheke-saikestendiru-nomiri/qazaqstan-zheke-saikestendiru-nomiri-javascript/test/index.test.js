import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, QazaqstanZhekeSaikestendiruNomiri, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["950101300016", { valid: true }],
    ["850101701234", { valid: false, error: "Structure" }],
    ["851301501234", { valid: false, error: "Date" }],
    ["8501015012", { valid: false, error: "Length" }],
    ["050101300016", { valid: false, error: "Checksum" }],
    ["§50101300016", { valid: false, error: "Characters" }],
];

describe("@publicprojects/qazaqstan-zheke-saikestendiru-nomiri-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("950101300016"), { valid: true });
        assert.equal(isValid("950101300016"), true);
        const id = QazaqstanZhekeSaikestendiruNomiri.parse("950101300016");
        assert.equal(id.value, compact("950101300016"));
        assert.equal(id.value, "950101300016");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(QazaqstanZhekeSaikestendiruNomiri.tryParse("950101300016")?.equals(id), true);
        assert.equal(QazaqstanZhekeSaikestendiruNomiri.parse(compact("950101300016")).equals(id), true);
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
                assert.equal(QazaqstanZhekeSaikestendiruNomiri.parse(value).value, compact(value));
            } else {
                assert.throws(() => QazaqstanZhekeSaikestendiruNomiri.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(QazaqstanZhekeSaikestendiruNomiri.tryParse(value), undefined);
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
        const example = [..."950101300016"];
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
        assert.doesNotThrow(() => validate("\ud800" + "950101300016"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§50101300016"), { valid: false, error: "Characters" });
        assert.throws(() => QazaqstanZhekeSaikestendiruNomiri.parse("§50101300016"), IdentifierError);
        try {
            QazaqstanZhekeSaikestendiruNomiri.parse("§50101300016");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(QazaqstanZhekeSaikestendiruNomiri.tryParse("§50101300016"), undefined);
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
        assert.throws(() => QazaqstanZhekeSaikestendiruNomiri.parse(undefined), { name: "TypeError", message: /^QazaqstanZhekeSaikestendiruNomiri\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => QazaqstanZhekeSaikestendiruNomiri.tryParse(undefined), { name: "TypeError", message: /^QazaqstanZhekeSaikestendiruNomiri\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new QazaqstanZhekeSaikestendiruNomiri(Symbol("QazaqstanZhekeSaikestendiruNomiri"), "950101300016"), TypeError);
    });
});

describe("@publicprojects/qazaqstan-zheke-saikestendiru-nomiri-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("050101300016"), { valid: false, error: "Checksum" });
    });
});
