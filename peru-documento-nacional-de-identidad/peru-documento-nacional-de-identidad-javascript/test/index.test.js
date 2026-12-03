import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, PeruDocumentoNacionalDeIdentidad, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["10117410-2", { valid: true }],
    ["10117410", { valid: true }],
    ["10117410-G", { valid: true }],
    ["10117410-3", { valid: false, error: "Checksum" }],
    ["1011741020", { valid: false, error: "Length" }],
    ["§0117410-2", { valid: false, error: "Characters" }],
];

describe("@publicprojects/peru-documento-nacional-de-identidad-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("10117410-2"), { valid: true });
        assert.equal(isValid("10117410-2"), true);
        const id = PeruDocumentoNacionalDeIdentidad.parse("10117410-2");
        assert.equal(id.value, compact("10117410-2"));
        assert.equal(id.value, "101174102");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(PeruDocumentoNacionalDeIdentidad.tryParse("10117410-2")?.equals(id), true);
        assert.equal(PeruDocumentoNacionalDeIdentidad.parse(compact("10117410-2")).equals(id), true);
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
                assert.equal(PeruDocumentoNacionalDeIdentidad.parse(value).value, compact(value));
            } else {
                assert.throws(() => PeruDocumentoNacionalDeIdentidad.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(PeruDocumentoNacionalDeIdentidad.tryParse(value), undefined);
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
        const example = [..."10117410-2"];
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
        assert.doesNotThrow(() => validate("\ud800" + "10117410-2"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§0117410-2"), { valid: false, error: "Characters" });
        assert.throws(() => PeruDocumentoNacionalDeIdentidad.parse("§0117410-2"), IdentifierError);
        try {
            PeruDocumentoNacionalDeIdentidad.parse("§0117410-2");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(PeruDocumentoNacionalDeIdentidad.tryParse("§0117410-2"), undefined);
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
        assert.throws(() => PeruDocumentoNacionalDeIdentidad.parse(undefined), { name: "TypeError", message: /^PeruDocumentoNacionalDeIdentidad\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => PeruDocumentoNacionalDeIdentidad.tryParse(undefined), { name: "TypeError", message: /^PeruDocumentoNacionalDeIdentidad\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new PeruDocumentoNacionalDeIdentidad(Symbol("PeruDocumentoNacionalDeIdentidad"), "10117410-2"), TypeError);
    });
});

describe("@publicprojects/peru-documento-nacional-de-identidad-with-javascript: scheme-specific cases", () => {
    test("accepts with or without the check character", () => {
        // The bare eight-digit number has no check to fail.
        assert.deepEqual(validate("10117410"), { valid: true });
        // The letter form of the check character is accepted (G pairs with digit 2).
        assert.deepEqual(validate("10117410-G"), { valid: true });
        // A wrong check digit is rejected.
        assert.deepEqual(validate("10117410-3"), { valid: false, error: "Checksum" });
    });

    test("covers worked cases", () => {
        assert.deepEqual(validate("1011741020"), { valid: false, error: "Length" });
    });
});
