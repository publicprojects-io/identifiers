import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, CostaRicaCedulaDeIdentidad, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["1-0613-0584", { valid: true }],
    ["1-613-584", { valid: true }],
    ["0106130584", { valid: true }],
    ["0006130584", { valid: false, error: "Structure" }],
    ["10613058", { valid: false, error: "Length" }],
    ["§-0613-0584", { valid: false, error: "Characters" }],
];

describe("@publicprojects/costa-rica-cedula-de-identidad-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("1-0613-0584"), { valid: true });
        assert.equal(isValid("1-0613-0584"), true);
        const id = CostaRicaCedulaDeIdentidad.parse("1-0613-0584");
        assert.equal(id.value, compact("1-0613-0584"));
        assert.equal(id.value, "106130584");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(CostaRicaCedulaDeIdentidad.tryParse("1-0613-0584")?.equals(id), true);
        assert.equal(CostaRicaCedulaDeIdentidad.parse(compact("1-0613-0584")).equals(id), true);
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
                assert.equal(CostaRicaCedulaDeIdentidad.parse(value).value, compact(value));
            } else {
                assert.throws(() => CostaRicaCedulaDeIdentidad.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(CostaRicaCedulaDeIdentidad.tryParse(value), undefined);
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
        const example = [..."1-0613-0584"];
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
        assert.doesNotThrow(() => validate("\ud800" + "1-0613-0584"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§-0613-0584"), { valid: false, error: "Characters" });
        assert.throws(() => CostaRicaCedulaDeIdentidad.parse("§-0613-0584"), IdentifierError);
        try {
            CostaRicaCedulaDeIdentidad.parse("§-0613-0584");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(CostaRicaCedulaDeIdentidad.tryParse("§-0613-0584"), undefined);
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
        assert.throws(() => CostaRicaCedulaDeIdentidad.parse(undefined), { name: "TypeError", message: /^CostaRicaCedulaDeIdentidad\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => CostaRicaCedulaDeIdentidad.tryParse(undefined), { name: "TypeError", message: /^CostaRicaCedulaDeIdentidad\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new CostaRicaCedulaDeIdentidad(Symbol("CostaRicaCedulaDeIdentidad"), "1-0613-0584"), TypeError);
    });
});

describe("@publicprojects/costa-rica-cedula-de-identidad-with-javascript: scheme-specific cases", () => {
    test("reads the dashed form", () => {
        // The dashed form with short parts is zero-padded to nine digits.
        assert.equal(compact("1-613-584"), "106130584");
        // That padded form is then accepted.
        assert.deepEqual(validate("1-613-584"), { valid: true });
        // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
        assert.equal(compact("\u00a01-613-584\u3000"), "106130584");
        assert.deepEqual(validate("\u00a01-613-584\u3000"), { valid: true });
        assert.deepEqual(validate("\u001c1-613-584"), { valid: false, error: "Characters" });
        // The ten-digit form with a leading zero is accepted.
        assert.deepEqual(validate("0106130584"), { valid: true });
        // After the leading zero is dropped, province 0 remains, which does not exist.
        assert.deepEqual(validate("0006130584"), { valid: false, error: "Structure" });
    });

    test("covers worked cases", () => {
        assert.deepEqual(validate("10613058"), { valid: false, error: "Length" });
    });
});
