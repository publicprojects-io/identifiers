import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, HongKongIdentityCard, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["A123456(3)", { valid: true }],
    ["A1234563", { valid: true }],
    ["A123456(4)", { valid: false, error: "Checksum" }],
    ["123456AB(3)", { valid: false, error: "Structure" }],
    ["A12345(3)", { valid: false, error: "Length" }],
    ["a123456(3)", { valid: false, error: "Characters" }],
    ["AB123402(A)", { valid: true }],
    ["A123404(0)", { valid: true }],
    ["ABC12345(6)", { valid: false, error: "Structure" }],
    ["A123456(B)", { valid: false, error: "Structure" }],
    ["§123456(3)", { valid: false, error: "Characters" }],
];

describe("@publicprojects/hong-kong-identity-card-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("A123456(3)"), { valid: true });
        assert.equal(isValid("A123456(3)"), true);
        const id = HongKongIdentityCard.parse("A123456(3)");
        assert.equal(id.value, compact("A123456(3)"));
        assert.equal(id.value, "A1234563");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(HongKongIdentityCard.tryParse("A123456(3)")?.equals(id), true);
        assert.equal(HongKongIdentityCard.parse(compact("A123456(3)")).equals(id), true);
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
                assert.equal(HongKongIdentityCard.parse(value).value, compact(value));
            } else {
                assert.throws(() => HongKongIdentityCard.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(HongKongIdentityCard.tryParse(value), undefined);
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
        const example = [..."A123456(3)"];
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
        assert.doesNotThrow(() => validate("\ud800" + "A123456(3)"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§123456(3)"), { valid: false, error: "Characters" });
        assert.throws(() => HongKongIdentityCard.parse("§123456(3)"), IdentifierError);
        try {
            HongKongIdentityCard.parse("§123456(3)");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(HongKongIdentityCard.tryParse("§123456(3)"), undefined);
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
        assert.throws(() => HongKongIdentityCard.parse(undefined), { name: "TypeError", message: /^HongKongIdentityCard\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => HongKongIdentityCard.tryParse(undefined), { name: "TypeError", message: /^HongKongIdentityCard\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new HongKongIdentityCard(Symbol("HongKongIdentityCard"), "A123456(3)"), TypeError);
    });
});

describe("@publicprojects/hong-kong-identity-card-with-javascript: scheme-specific cases", () => {
    test("checks one and two letter prefixes", () => {
        assert.deepEqual(validate("A123456(3)"), { valid: true });
        assert.deepEqual(validate("AB123402(A)"), { valid: true });
        assert.deepEqual(validate("A123404(0)"), { valid: true });
        assert.deepEqual(validate("ABC12345(6)"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("A123456(B)"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("A123456(4)"), { valid: false, error: "Checksum" });
    });
});
