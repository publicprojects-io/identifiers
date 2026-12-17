import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, ItaliaCodiceFiscale, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["RSSMRA85T10A562S", { valid: true }],
    ["RSSMRA85T10A562T", { valid: false, error: "Checksum" }],
    ["RSSMRA85F10A562S", { valid: false, error: "Date" }],
    ["RSSMRA85T32A562S", { valid: false, error: "Date" }],
    ["1SSMRA85T10A562S", { valid: false, error: "Structure" }],
    ["RSSMRA85T10A562", { valid: false, error: "Length" }],
    ["rssmra85t10a562s", { valid: false, error: "Characters" }],
    ["RSSMRA62B25E205I", { valid: true }],
    ["RSSMRA62B25E205Y", { valid: false, error: "Checksum" }],
    ["RSSMRA85T50A562W", { valid: true }],
    ["RSSMRA85T10A56NH", { valid: true }],
    ["RSSMRA85G10A562S", { valid: false, error: "Date" }],
    ["RSSMRA85B70A562S", { valid: false, error: "Date" }],
    ["RSSMRA85T101562S", { valid: false, error: "Structure" }],
    ["§SSMRA85T10A562S", { valid: false, error: "Characters" }],
];

describe("@publicprojects/italia-codice-fiscale-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("RSSMRA85T10A562S"), { valid: true });
        assert.equal(isValid("RSSMRA85T10A562S"), true);
        const id = ItaliaCodiceFiscale.parse("RSSMRA85T10A562S");
        assert.equal(id.value, compact("RSSMRA85T10A562S"));
        assert.equal(id.value, "RSSMRA85T10A562S");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(ItaliaCodiceFiscale.tryParse("RSSMRA85T10A562S")?.equals(id), true);
        assert.equal(ItaliaCodiceFiscale.parse(compact("RSSMRA85T10A562S")).equals(id), true);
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
                assert.equal(ItaliaCodiceFiscale.parse(value).value, compact(value));
            } else {
                assert.throws(() => ItaliaCodiceFiscale.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(ItaliaCodiceFiscale.tryParse(value), undefined);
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
        const example = [..."RSSMRA85T10A562S"];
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
        assert.doesNotThrow(() => validate("\ud800" + "RSSMRA85T10A562S"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§SSMRA85T10A562S"), { valid: false, error: "Characters" });
        assert.throws(() => ItaliaCodiceFiscale.parse("§SSMRA85T10A562S"), IdentifierError);
        try {
            ItaliaCodiceFiscale.parse("§SSMRA85T10A562S");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(ItaliaCodiceFiscale.tryParse("§SSMRA85T10A562S"), undefined);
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
        assert.throws(() => ItaliaCodiceFiscale.parse(undefined), { name: "TypeError", message: /^ItaliaCodiceFiscale\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => ItaliaCodiceFiscale.tryParse(undefined), { name: "TypeError", message: /^ItaliaCodiceFiscale\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new ItaliaCodiceFiscale(Symbol("ItaliaCodiceFiscale"), "RSSMRA85T10A562S"), TypeError);
    });
});

describe("@publicprojects/italia-codice-fiscale-with-javascript: scheme-specific cases", () => {
    test("covers worked cases", () => {
        assert.deepEqual(validate("RSSMRA62B25E205I"), { valid: true });
        assert.deepEqual(validate("RSSMRA62B25E205Y"), { valid: false, error: "Checksum" });
    });

    test("checks female day and omocodia", () => {
        assert.deepEqual(validate("RSSMRA85T50A562W"), { valid: true });
        assert.deepEqual(validate("RSSMRA85T10A56NH"), { valid: true });
        assert.deepEqual(validate("RSSMRA85G10A562S"), { valid: false, error: "Date" });
        assert.deepEqual(validate("RSSMRA85B70A562S"), { valid: false, error: "Date" });
        assert.deepEqual(validate("RSSMRA85T101562S"), { valid: false, error: "Structure" });
    });
});
