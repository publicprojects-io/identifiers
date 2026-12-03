import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { AlbaCommunityHealthIndex, compact, ERROR_MESSAGES, IdentifierError, isValid, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["010180 1238", { valid: true }],
    ["0101801239", { valid: false, error: "Checksum" }],
    ["3201801238", { valid: false, error: "Date" }],
    ["010101001", { valid: false, error: "Length" }],
    ["§10180 1238", { valid: false, error: "Characters" }],
];

describe("@publicprojects/alba-community-health-index-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("010180 1238"), { valid: true });
        assert.equal(isValid("010180 1238"), true);
        const id = AlbaCommunityHealthIndex.parse("010180 1238");
        assert.equal(id.value, compact("010180 1238"));
        assert.equal(id.value, "0101801238");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(AlbaCommunityHealthIndex.tryParse("010180 1238")?.equals(id), true);
        assert.equal(AlbaCommunityHealthIndex.parse(compact("010180 1238")).equals(id), true);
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
                assert.equal(AlbaCommunityHealthIndex.parse(value).value, compact(value));
            } else {
                assert.throws(() => AlbaCommunityHealthIndex.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(AlbaCommunityHealthIndex.tryParse(value), undefined);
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
        const example = [..."010180 1238"];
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
        assert.doesNotThrow(() => validate("\ud800" + "010180 1238"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§10180 1238"), { valid: false, error: "Characters" });
        assert.throws(() => AlbaCommunityHealthIndex.parse("§10180 1238"), IdentifierError);
        try {
            AlbaCommunityHealthIndex.parse("§10180 1238");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(AlbaCommunityHealthIndex.tryParse("§10180 1238"), undefined);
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
        assert.throws(() => AlbaCommunityHealthIndex.parse(undefined), { name: "TypeError", message: /^AlbaCommunityHealthIndex\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => AlbaCommunityHealthIndex.tryParse(undefined), { name: "TypeError", message: /^AlbaCommunityHealthIndex\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new AlbaCommunityHealthIndex(Symbol("AlbaCommunityHealthIndex"), "010180 1238"), TypeError);
    });
});

describe("@publicprojects/alba-community-health-index-with-javascript: scheme-specific cases", () => {
    test("rejects wrong check and bad date", () => {
        // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
        assert.deepEqual(validate("0101801239"), { valid: false, error: "Checksum" });
        // Day 32 does not exist in any month, so the date rule fires before the checksum.
        assert.deepEqual(validate("3201801238"), { valid: false, error: "Date" });
        // Nine digits is one short of the required ten.
        assert.deepEqual(validate("010101001"), { valid: false, error: "Length" });
    });
});
