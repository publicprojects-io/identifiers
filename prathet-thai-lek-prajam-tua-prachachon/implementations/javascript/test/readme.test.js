// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, IdentifierError, isValid, validate, PrathetThaiLekPrajamTuaPrachachon } from "../src/index.js";

/** @typedef {import("../src/index.js").ErrorKind} ErrorKind */

describe("README", () => {
    test("README: Quick start", () => {
        // A well-formed value passes.
        assert.deepEqual(validate("1-1017-00203-51-4"), { valid: true });
        assert.equal(isValid("1-1017-00203-51-4"), true);

        // A malformed value fails with the rule it broke.
        assert.deepEqual(validate("§-1017-00203-51-4"), { valid: false, error: "Characters" });
    });
    test("README: 1. Validate what the user typed", () => {
        const typed = "1-1017-00203-51-4";
        const result = validate(typed);
        if (result.valid) {
            // Accept the value.
        }
        assert.equal(result.valid, true);
    });
    test("README: 2. Tell the user what is wrong", () => {
        /**
         * @param {ErrorKind} error
         * @returns {string}
         */
        function message(error) {
            switch (error) {
                case "Characters":
                    return "This number contains characters that are not allowed.";
                case "Length":
                    return "This number has the wrong number of characters.";
                case "Checksum":
                    return "This number looks mistyped: its check digit does not match.";
                case "Date":
                    return "The date of birth in this number is not a real date.";
                case "Structure":
                    return "This number does not follow the issuing rules.";
            }
        }

        const result = validate("§-1017-00203-51-4");
        assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
    });
    test("README: 3. Keep the validated value", () => {
        /**
         * @param {PrathetThaiLekPrajamTuaPrachachon} id
         * @returns {string}
         */
        function record(id) {
            return `stored ${id.value.length} characters`;
        }

        const id = PrathetThaiLekPrajamTuaPrachachon.parse("1-1017-00203-51-4");
        assert.equal(id.value, "1101700203514");
        assert.equal(record(id), "stored 13 characters");
    });
    test("README: 4. Normalize before storing", () => {
        assert.equal(compact("1-1017-00203-51-4"), "1101700203514");
    });
    test("README: 5. Check many values at once", () => {
        const inputs = ["1-1017-00203-51-4", "§-1017-00203-51-4", ""];
        const accepted = inputs.filter((value) => isValid(value));
        assert.deepEqual(accepted, ["1-1017-00203-51-4"]);

        const problems = inputs
            .map((value) => validate(value))
            .filter((result) => !result.valid);
        assert.equal(problems.length, 2);
    });
    test("README: 6. Catch an invalid value", () => {
        try {
            PrathetThaiLekPrajamTuaPrachachon.parse("§-1017-00203-51-4");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
        }
        assert.equal(PrathetThaiLekPrajamTuaPrachachon.tryParse("§-1017-00203-51-4"), undefined);
    });
});
