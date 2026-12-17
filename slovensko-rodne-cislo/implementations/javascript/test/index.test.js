import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, SlovenskoRodneCislo, validate } from "../src/index.js";

/** @typedef {import("../src/index.js").ValidationResult} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {ReadonlyArray<readonly [string, ValidationResult]>}
 */
const WORKED = [
    ["736028/5163", { valid: true }],
    ["710319/2745", { valid: true }],
    ["535319/123", { valid: true }],
    ["710319/2746", { valid: false, error: "Checksum" }],
    ["711319/2745", { valid: false, error: "Date" }],
    ["710319/123", { valid: false, error: "Structure" }],
    ["71031927", { valid: false, error: "Length" }],
    ["530101/123", { valid: true }],
    ["540101/123", { valid: false, error: "Structure" }],
    ["047101/0012", { valid: true }],
    ["800101/0040", { valid: true }],
    ["010229/0016", { valid: false, error: "Date" }],
    ["736028/5164", { valid: false, error: "Checksum" }],
    ["§36028/5163", { valid: false, error: "Characters" }],
];

describe("@publicprojects/slovensko-rodne-cislo-with-javascript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        assert.deepEqual(validate("736028/5163"), { valid: true });
        assert.equal(isValid("736028/5163"), true);
        const id = SlovenskoRodneCislo.parse("736028/5163");
        assert.equal(id.value, compact("736028/5163"));
        assert.equal(id.value, "7360285163");
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal(SlovenskoRodneCislo.tryParse("736028/5163")?.equals(id), true);
        assert.equal(SlovenskoRodneCislo.parse(compact("736028/5163")).equals(id), true);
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
                assert.equal(SlovenskoRodneCislo.parse(value).value, compact(value));
            } else {
                assert.throws(() => SlovenskoRodneCislo.parse(value), { name: "IdentifierError", kind: expected.error });
                assert.equal(SlovenskoRodneCislo.tryParse(value), undefined);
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
        const example = [..."736028/5163"];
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
        assert.doesNotThrow(() => validate("\ud800" + "736028/5163"));
    });

    test("errors name the rule and never echo the input", () => {
        assert.deepEqual(validate("§36028/5163"), { valid: false, error: "Characters" });
        assert.throws(() => SlovenskoRodneCislo.parse("§36028/5163"), IdentifierError);
        try {
            SlovenskoRodneCislo.parse("§36028/5163");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }
        assert.equal(SlovenskoRodneCislo.tryParse("§36028/5163"), undefined);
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
        assert.throws(() => SlovenskoRodneCislo.parse(undefined), { name: "TypeError", message: /^SlovenskoRodneCislo\.parse:/ });
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => SlovenskoRodneCislo.tryParse(undefined), { name: "TypeError", message: /^SlovenskoRodneCislo\.tryParse:/ });
    });

    test("the constructor is private", () => {
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new SlovenskoRodneCislo(Symbol("SlovenskoRodneCislo"), "736028/5163"), TypeError);
    });
});

describe("@publicprojects/slovensko-rodne-cislo-with-javascript: scheme-specific cases", () => {
    test("checks nine digit overflow month and mod11", () => {
        assert.deepEqual(validate("530101/123"), { valid: true });
        assert.deepEqual(validate("540101/123"), { valid: false, error: "Structure" });
        assert.deepEqual(validate("047101/0012"), { valid: true });
        assert.deepEqual(validate("800101/0040"), { valid: true });
        assert.deepEqual(validate("010229/0016"), { valid: false, error: "Date" });
        assert.deepEqual(validate("736028/5164"), { valid: false, error: "Checksum" });
    });
});
