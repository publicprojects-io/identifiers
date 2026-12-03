// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { compact, IdentifierError, isValid, validate, LiechtensteinNationalIdentityCardNumber } from "../src/index.js";

/** @typedef {import("../src/index.js").ErrorKind} ErrorKind */

describe("README", () => {
    test("README: Quick start", () => {
        // A well-formed value passes.
        assert.deepEqual(validate("ID022143586"), { valid: true });
        assert.equal(isValid("ID022143586"), true);

        // A malformed value fails with the rule it broke.
        assert.deepEqual(validate("§D022143586"), { valid: false, error: "Characters" });
    });
    test("README: 1. Validate what the user typed", () => {
        const typed = "ID022143586";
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

        const result = validate("§D022143586");
        assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
    });
    test("README: 3. Keep the validated value", () => {
        /**
         * @param {LiechtensteinNationalIdentityCardNumber} id
         * @returns {string}
         */
        function record(id) {
            return `stored ${id.value.length} characters`;
        }

        const id = LiechtensteinNationalIdentityCardNumber.parse("ID022143586");
        assert.equal(id.value, "ID022143586");
        assert.equal(record(id), "stored 11 characters");
    });
    test("README: 4. Normalize before storing", () => {
        assert.equal(compact("ID022143586"), "ID022143586");
    });
    test("README: 5. Check many values at once", () => {
        const inputs = ["ID022143586", "§D022143586", ""];
        const accepted = inputs.filter((value) => isValid(value));
        assert.deepEqual(accepted, ["ID022143586"]);

        const problems = inputs
            .map((value) => validate(value))
            .filter((result) => !result.valid);
        assert.equal(problems.length, 2);
    });
    test("README: 6. Catch an invalid value", () => {
        try {
            LiechtensteinNationalIdentityCardNumber.parse("§D022143586");
            assert.fail("expected an IdentifierError");
        } catch (error) {
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
        }
        assert.equal(LiechtensteinNationalIdentityCardNumber.tryParse("§D022143586"), undefined);
    });
});
