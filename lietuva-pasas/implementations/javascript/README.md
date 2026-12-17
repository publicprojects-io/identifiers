# @publicprojects/lietuva-pasas-with-javascript

Validate the **Lithuanian Passport Number** of **Lithuania** — Pasas (Lietuva) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`lietuva-pasas`](https://github.com/publicprojects-io/lietuva-pasas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight-digit passport-document number printed on the Lithuanian passport (the same document number form is also used on the national ID card).

**Where to find it:** Lithuanian passport (Pasas) and national ID card issued by the Migration Department.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Lithuanian Passport Number |
| Native name | Pasas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/lietuva-pasas-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/lietuva-pasas-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("12345678"), { valid: true });
assert.equal(isValid("12345678"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§2345678"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/lietuva-pasas-with-javascript";

const typed = "12345678";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/lietuva-pasas-with-javascript";

/** @typedef {import("@publicprojects/lietuva-pasas-with-javascript").ErrorKind} ErrorKind */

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

const result = validate("§2345678");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { LietuvaPasas } from "@publicprojects/lietuva-pasas-with-javascript";

/**
 * @param {LietuvaPasas} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = LietuvaPasas.parse("12345678");
assert.equal(id.value, "12345678");
assert.equal(record(id), "stored 8 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/lietuva-pasas-with-javascript";

assert.equal(compact("12345678"), "12345678");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/lietuva-pasas-with-javascript";

const inputs = ["12345678", "§2345678", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["12345678"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { LietuvaPasas, IdentifierError } from "@publicprojects/lietuva-pasas-with-javascript";

try {
    LietuvaPasas.parse("§2345678");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(LietuvaPasas.tryParse("§2345678"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678` | `{ valid: true }` |
| `1234567` | `{ valid: false, error: "Length" }` |
| `§2345678` | `{ valid: false, error: "Characters" }` |

## Format

8-digit passport or identity card number.

## Validation rules

Eight digits, for a passport or an identity card. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2345678` |
| `"Length"` | too few or too many characters once separators are removed | `1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `LietuvaPasas` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
| `ErrorKind` | `"Characters" \| "Length" \| "Checksum" \| "Date" \| "Structure"` (a JSDoc and TypeScript type). |
| `IdentifierError` | Thrown by `parse`; `kind` names the rule, `message` describes it. |
| `ERROR_MESSAGES` | The description of each `ErrorKind`. |

Every exported function throws a `TypeError` when given something that is not a string: that is a programming error, not invalid data. Full documentation is in the JSDoc comments in [src/index.js](src/index.js); [src/index.d.ts](src/index.d.ts) declares the same API for TypeScript.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the JSDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Vanilla.** Plain JavaScript, no build step, no dependencies of any kind; the tests use only `node:test` and `node:assert`.
- **Typed.** JSDoc types throughout, checked with `tsc --checkJs --strict`, and hand-written TypeScript declarations that the tests are type-checked against.
- **UTF-16 aware.** Character tests match ASCII only, as the Rust crate's byte tests do.
- **Same as Rust.** Results match the Rust crate `lietuva-pasas` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pnpm test   # node --test: unit tests, worked examples and the README examples
```

## References

- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)
- [Specification](spec/index.md)
- Lily Design System `lietuva-pasas-input` and `lietuva-pasas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
