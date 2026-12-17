import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { ArgentinaCodigoUnicoDeIdentificacionLaboral, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["20-12345678-6", { valid: true }],
    ["2012345678", { valid: false, error: "Length" }],
    ["00123456786", { valid: false, error: "Structure" }],
    ["30123456786", { valid: false, error: "Checksum" }],
    ["§0-12345678-6", { valid: false, error: "Characters" }],
];

describe("@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("20-12345678-6"), { valid: true });
        assert.equal(isValid("20-12345678-6"), true);
        const id = ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("20-12345678-6");
        assert.equal(id.value, compact("20-12345678-6"));
        assert.equal(id.value, "20123456786");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("20-12345678-6")?.equals(id), true);
        assert.equal(ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(compact("20-12345678-6")).equals(id), true);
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
                assert.equal(ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value).value, compact(value));
            } else {
                assert.throws(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse(value), undefined);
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
        const example = [..."20-12345678-6"];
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
        assert.doesNotThrow(() => validate("\ud800" + "20-12345678-6"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§0-12345678-6"), { valid: false, error: "Characters" });
        assert.throws(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6"), IdentifierError);
        try {
            ArgentinaCodigoUnicoDeIdentificacionLaboral.parse("§0-12345678-6");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse("§0-12345678-6"), undefined);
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
        assert.throws(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(undefined), { name: "TypeError", message: /^ArgentinaCodigoUnicoDeIdentificacionLaboral\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse(undefined), { name: "TypeError", message: /^ArgentinaCodigoUnicoDeIdentificacionLaboral\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new ArgentinaCodigoUnicoDeIdentificacionLaboral(Symbol("ArgentinaCodigoUnicoDeIdentificacionLaboral"), "20-12345678-6"), TypeError);
    });
});

describe("@publicprojects/argentina-codigo-unico-de-identificacion-laboral-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("2012345678"), { valid: false, error: "Length" });
        assert.deepEqual(validate("00123456786"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("30123456786"), { valid: false, error: "Checksum" });
    });
});
