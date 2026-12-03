import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, RomaniaCodNumericPersonal, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["1800101221144", { valid: true }],
    ["1800101221145", { valid: false, error: "Checksum" }],
    ["1800101991144", { valid: false, error: "Structure" }],
    ["1800231221144", { valid: false, error: "Date" }],
    ["180010122114", { valid: false, error: "Length" }],
    ["180010122114x", { valid: false, error: "Characters" }],
    ["5000229510010", { valid: true }],
    ["7990229010012", { valid: true }],
    ["1800101010041", { valid: true }],
    ["0800101221144", { valid: false, error: "Structure" }],
    ["1800101471144", { valid: false, error: "Structure" }],
    ["3000229010010", { valid: false, error: "Date" }],
    ["§800101221144", { valid: false, error: "Characters" }],
];

describe("@publicprojects/romania-cod-numeric-personal-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("1800101221144"), { valid: true });
        assert.equal(isValid("1800101221144"), true);
        const id = RomaniaCodNumericPersonal.parse("1800101221144");
        assert.equal(id.value, compact("1800101221144"));
        assert.equal(id.value, "1800101221144");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(RomaniaCodNumericPersonal.tryParse("1800101221144")?.equals(id), true);
        assert.equal(RomaniaCodNumericPersonal.parse(compact("1800101221144")).equals(id), true);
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
                assert.equal(RomaniaCodNumericPersonal.parse(value).value, compact(value));
            } else {
                assert.throws(() => RomaniaCodNumericPersonal.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(RomaniaCodNumericPersonal.tryParse(value), undefined);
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
        const example = [..."1800101221144"];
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
        assert.doesNotThrow(() => validate("\ud800" + "1800101221144"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§800101221144"), { valid: false, error: "Characters" });
        assert.throws(() => RomaniaCodNumericPersonal.parse("§800101221144"), IdentifierError);
        try {
            RomaniaCodNumericPersonal.parse("§800101221144");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(RomaniaCodNumericPersonal.tryParse("§800101221144"), undefined);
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
        assert.throws(() => RomaniaCodNumericPersonal.parse(undefined), { name: "TypeError", message: /^RomaniaCodNumericPersonal\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => RomaniaCodNumericPersonal.tryParse(undefined), { name: "TypeError", message: /^RomaniaCodNumericPersonal\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new RomaniaCodNumericPersonal(Symbol("RomaniaCodNumericPersonal"), "1800101221144"), TypeError);
    });
});

describe("@publicprojects/romania-cod-numeric-personal-with-javascript: scheme-specific cases", () => {
    test("checks counties foreigners and remainder ten", () => {
        assert.deepEqual(validate("5000229510010"), { valid: true });
        assert.deepEqual(validate("7990229010012"), { valid: true });
        assert.deepEqual(validate("1800101010041"), { valid: true });
        assert.deepEqual(validate("0800101221144"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("1800101471144"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("3000229010010"), { valid: false, error: "Date" });
        assert.deepEqual(validate("1800101221145"), { valid: false, error: "Checksum" });
    });
});
