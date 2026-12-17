import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { AustraliaIndividualHealthcareIdentifier, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["8003 6087 6543 2109", { valid: true }],
    ["800360876543210", { valid: false, error: "Length" }],
    ["0003608765432109", { valid: false, error: "Structure" }],
    ["8003600765432109", { valid: false, error: "Checksum" }],
    ["§003 6087 6543 2109", { valid: false, error: "Characters" }],
];

describe("@publicprojects/australia-individual-healthcare-identifier-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("8003 6087 6543 2109"), { valid: true });
        assert.equal(isValid("8003 6087 6543 2109"), true);
        const id = AustraliaIndividualHealthcareIdentifier.parse("8003 6087 6543 2109");
        assert.equal(id.value, compact("8003 6087 6543 2109"));
        assert.equal(id.value, "8003608765432109");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(AustraliaIndividualHealthcareIdentifier.tryParse("8003 6087 6543 2109")?.equals(id), true);
        assert.equal(AustraliaIndividualHealthcareIdentifier.parse(compact("8003 6087 6543 2109")).equals(id), true);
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
                assert.equal(AustraliaIndividualHealthcareIdentifier.parse(value).value, compact(value));
            } else {
                assert.throws(() => AustraliaIndividualHealthcareIdentifier.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(AustraliaIndividualHealthcareIdentifier.tryParse(value), undefined);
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
        const example = [..."8003 6087 6543 2109"];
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
        assert.doesNotThrow(() => validate("\ud800" + "8003 6087 6543 2109"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§003 6087 6543 2109"), { valid: false, error: "Characters" });
        assert.throws(() => AustraliaIndividualHealthcareIdentifier.parse("§003 6087 6543 2109"), IdentifierError);
        try {
            AustraliaIndividualHealthcareIdentifier.parse("§003 6087 6543 2109");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(AustraliaIndividualHealthcareIdentifier.tryParse("§003 6087 6543 2109"), undefined);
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
        assert.throws(() => AustraliaIndividualHealthcareIdentifier.parse(undefined), { name: "TypeError", message: /^AustraliaIndividualHealthcareIdentifier\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => AustraliaIndividualHealthcareIdentifier.tryParse(undefined), { name: "TypeError", message: /^AustraliaIndividualHealthcareIdentifier\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new AustraliaIndividualHealthcareIdentifier(Symbol("AustraliaIndividualHealthcareIdentifier"), "8003 6087 6543 2109"), TypeError);
    });
});

describe("@publicprojects/australia-individual-healthcare-identifier-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("800360876543210"), { valid: false, error: "Length" });
        assert.deepEqual(validate("0003608765432109"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("8003600765432109"), { valid: false, error: "Checksum" });
    });
});
