import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, LuxembourgMatricule, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["1893 1201 05732", { valid: true }],
    ["1893120105742", { valid: false, error: "Checksum" }],
    ["1893120105733", { valid: false, error: "Checksum" }],
    ["1893130105732", { valid: false, error: "Date" }],
    ["189312010573", { valid: false, error: "Length" }],
    ["§893 1201 05732", { valid: false, error: "Characters" }],
];

describe("@publicprojects/luxembourg-matricule-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("1893 1201 05732"), { valid: true });
        assert.equal(isValid("1893 1201 05732"), true);
        const id = LuxembourgMatricule.parse("1893 1201 05732");
        assert.equal(id.value, compact("1893 1201 05732"));
        assert.equal(id.value, "1893120105732");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(LuxembourgMatricule.tryParse("1893 1201 05732")?.equals(id), true);
        assert.equal(LuxembourgMatricule.parse(compact("1893 1201 05732")).equals(id), true);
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
                assert.equal(LuxembourgMatricule.parse(value).value, compact(value));
            } else {
                assert.throws(() => LuxembourgMatricule.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(LuxembourgMatricule.tryParse(value), undefined);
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
        const example = [..."1893 1201 05732"];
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
        assert.doesNotThrow(() => validate("\ud800" + "1893 1201 05732"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§893 1201 05732"), { valid: false, error: "Characters" });
        assert.throws(() => LuxembourgMatricule.parse("§893 1201 05732"), IdentifierError);
        try {
            LuxembourgMatricule.parse("§893 1201 05732");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(LuxembourgMatricule.tryParse("§893 1201 05732"), undefined);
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
        assert.throws(() => LuxembourgMatricule.parse(undefined), { name: "TypeError", message: /^LuxembourgMatricule\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => LuxembourgMatricule.tryParse(undefined), { name: "TypeError", message: /^LuxembourgMatricule\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new LuxembourgMatricule(Symbol("LuxembourgMatricule"), "1893 1201 05732"), TypeError);
    });
});

describe("@publicprojects/luxembourg-matricule-with-javascript: scheme-specific cases", () => {
    test("rejects each check digit", () => {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        assert.deepEqual(validate("1893120105742"), { valid: false, error: "Checksum" });
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        assert.deepEqual(validate("1893120105733"), { valid: false, error: "Checksum" });
        // Month 13 does not exist, so the date rule fires before either check digit.
        assert.deepEqual(validate("1893130105732"), { valid: false, error: "Date" });
    });

    test("covers worked cases", () => {
        assert.deepEqual(validate("189312010573"), { valid: false, error: "Length" });
    });
});
