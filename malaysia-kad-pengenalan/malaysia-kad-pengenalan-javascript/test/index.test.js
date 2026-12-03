import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, MalaysiaKadPengenalan, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["800101-14-5678", { valid: true }],
    ["801301-14-5678", { valid: false, error: "Date" }],
    ["800431-14-5678", { valid: false, error: "Date" }],
    ["800101-14-567", { valid: false, error: "Length" }],
    ["800101-14-567x", { valid: false, error: "Characters" }],
    ["990229-14-5678", { valid: true }],
    ["800230-14-5678", { valid: false, error: "Date" }],
    ["§00101-14-5678", { valid: false, error: "Characters" }],
];

describe("@publicprojects/malaysia-kad-pengenalan-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("800101-14-5678"), { valid: true });
        assert.equal(isValid("800101-14-5678"), true);
        const id = MalaysiaKadPengenalan.parse("800101-14-5678");
        assert.equal(id.value, compact("800101-14-5678"));
        assert.equal(id.value, "800101145678");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(MalaysiaKadPengenalan.tryParse("800101-14-5678")?.equals(id), true);
        assert.equal(MalaysiaKadPengenalan.parse(compact("800101-14-5678")).equals(id), true);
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
                assert.equal(MalaysiaKadPengenalan.parse(value).value, compact(value));
            } else {
                assert.throws(() => MalaysiaKadPengenalan.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(MalaysiaKadPengenalan.tryParse(value), undefined);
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
        const example = [..."800101-14-5678"];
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
        assert.doesNotThrow(() => validate("\ud800" + "800101-14-5678"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§00101-14-5678"), { valid: false, error: "Characters" });
        assert.throws(() => MalaysiaKadPengenalan.parse("§00101-14-5678"), IdentifierError);
        try {
            MalaysiaKadPengenalan.parse("§00101-14-5678");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(MalaysiaKadPengenalan.tryParse("§00101-14-5678"), undefined);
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
        assert.throws(() => MalaysiaKadPengenalan.parse(undefined), { name: "TypeError", message: /^MalaysiaKadPengenalan\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => MalaysiaKadPengenalan.tryParse(undefined), { name: "TypeError", message: /^MalaysiaKadPengenalan\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new MalaysiaKadPengenalan(Symbol("MalaysiaKadPengenalan"), "800101-14-5678"), TypeError);
    });
});

describe("@publicprojects/malaysia-kad-pengenalan-with-javascript: scheme-specific cases", () => {
    test("checks month day and leap day", () => {
        assert.deepEqual(validate("800101-14-5678"), { valid: true });
        assert.deepEqual(validate("990229-14-5678"), { valid: true });
        assert.deepEqual(validate("800230-14-5678"), { valid: false, error: "Date" });
    });
});
