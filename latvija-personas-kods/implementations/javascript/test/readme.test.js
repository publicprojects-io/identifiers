// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, IdentifierError, isValid, validate, LatvijaPersonasKods } from "../src/index.js";

/** @typedef {import("../src/index.js").ErrorKind} ErrorKind */

describe("README", () => {
    test("README: Quick start", () => {
        // A well-formed value passes.
        assert.deepEqual(validate("161175-19997"), { valid: true });
        assert.equal(isValid("161175-19997"), true);

        // A malformed value fails with the rule it broke.
        assert.deepEqual(validate("§61175-19997"), { valid: false, error: "Characters" });
    });
    test("README: 1. Validate what the user typed", () => {
        const typed = "161175-19997";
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

        const result = validate("§61175-19997");
        assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
    });
    test("README: 3. Keep the validated value", () => {
        /**
         * @param {LatvijaPersonasKods} id
         * @returns {string}
         */
        function record(id) {
            return `stored ${id.value.length} characters`;
        }

        const id = LatvijaPersonasKods.parse("161175-19997");
        assert.equal(id.value, "16117519997");
        assert.equal(record(id), "stored 11 characters");
    });
    test("README: 4. Normalize before storing", () => {
        assert.equal(compact("161175-19997"), "16117519997");
    });
    test("README: 5. Check many values at once", () => {
        const inputs = ["161175-19997", "§61175-19997", ""];
        const accepted = inputs.filter((value) => isValid(value));
        assert.deepEqual(accepted, ["161175-19997"]);

        const problems = inputs
            .map((value) => validate(value))
            .filter((result) => !result.valid);
        assert.equal(problems.length, 2);
    });
    test("README: 6. Catch an invalid value", () => {
        try {
            LatvijaPersonasKods.parse("§61175-19997");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
        }
        assert.equal(LatvijaPersonasKods.tryParse("§61175-19997"), undefined);
    });
});
