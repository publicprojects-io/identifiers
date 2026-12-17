import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, MexicoClaveUnicaDeRegistroDePoblacion, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["GODE561231HDFRRN00", { valid: true }],
    ["HEGG560427MVZRRL04", { valid: true }],
    ["GODE561231HDFRRN0", { valid: false, error: "Length" }],
    ["0ODE561231HDFRRN00", { valid: false, error: "Structure" }],
    ["GODE560231HDFRRN00", { valid: false, error: "Date" }],
    ["AODE561231HDFRRN00", { valid: false, error: "Checksum" }],
    ["GODE560229XDFRRN04", { valid: true }],
    ["GODE561231ÑDFRRN00", { valid: false, error: "Structure" }],
    ["GODE561231ZDFRRN00", { valid: false, error: "Structure" }],
    ["§ODE561231HDFRRN00", { valid: false, error: "Characters" }],
];

describe("@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("GODE561231HDFRRN00"), { valid: true });
        assert.equal(isValid("GODE561231HDFRRN00"), true);
        const id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
        assert.equal(id.value, compact("GODE561231HDFRRN00"));
        assert.equal(id.value, "GODE561231HDFRRN00");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("GODE561231HDFRRN00")?.equals(id), true);
        assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.parse(compact("GODE561231HDFRRN00")).equals(id), true);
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
                assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.parse(value).value, compact(value));
            } else {
                assert.throws(() => MexicoClaveUnicaDeRegistroDePoblacion.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.tryParse(value), undefined);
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
        const example = [..."GODE561231HDFRRN00"];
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
        assert.doesNotThrow(() => validate("\ud800" + "GODE561231HDFRRN00"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§ODE561231HDFRRN00"), { valid: false, error: "Characters" });
        assert.throws(() => MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00"), IdentifierError);
        try {
            MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("§ODE561231HDFRRN00"), undefined);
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
        assert.throws(() => MexicoClaveUnicaDeRegistroDePoblacion.parse(undefined), { name: "TypeError", message: /^MexicoClaveUnicaDeRegistroDePoblacion\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => MexicoClaveUnicaDeRegistroDePoblacion.tryParse(undefined), { name: "TypeError", message: /^MexicoClaveUnicaDeRegistroDePoblacion\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new MexicoClaveUnicaDeRegistroDePoblacion(Symbol("MexicoClaveUnicaDeRegistroDePoblacion"), "GODE561231HDFRRN00"), TypeError);
    });
});

describe("@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("GODE561231HDFRRN0"), { valid: false, error: "Length" });
        assert.deepEqual(validate("0ODE561231HDFRRN00"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("GODE560231HDFRRN00"), { valid: false, error: "Date" });
        assert.deepEqual(validate("AODE561231HDFRRN00"), { valid: false, error: "Checksum" });
    });

    test("checks sex letter and enye", () => {
        assert.deepEqual(validate("GODE560229XDFRRN04"), { valid: true });
        assert.deepEqual(validate("GODE561231\u00d1DFRRN00"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("GODE561231ZDFRRN00"), { valid: false, error: "Structure" });
    });
});
