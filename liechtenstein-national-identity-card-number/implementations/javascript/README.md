# @publicprojects/liechtenstein-national-identity-card-number-with-javascript

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/liechtenstein-national-identity-card-number-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("ID022143586"), { valid: true });
assert.equal(isValid("ID022143586"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§D022143586"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

const typed = "ID022143586";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

/** @typedef {import("@publicprojects/liechtenstein-national-identity-card-number-with-javascript").ErrorKind} ErrorKind */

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
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { LiechtensteinNationalIdentityCardNumber } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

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
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

assert.equal(compact("ID022143586"), "ID022143586");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

const inputs = ["ID022143586", "§D022143586", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["ID022143586"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { LiechtensteinNationalIdentityCardNumber, IdentifierError } from "@publicprojects/liechtenstein-national-identity-card-number-with-javascript";

try {
    LiechtensteinNationalIdentityCardNumber.parse("§D022143586");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(LiechtensteinNationalIdentityCardNumber.tryParse("§D022143586"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ID022143586` | `{ valid: true }` |
| `ID0221435860` | `{ valid: false, error: "Length" }` |
| `0D022143586` | `{ valid: false, error: "Structure" }` |
| `§D022143586` | `{ valid: false, error: "Characters" }` |

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Validation rules

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§D022143586` |
| `"Length"` | too few or too many characters once separators are removed | `ID0221435860` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0D022143586` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `LiechtensteinNationalIdentityCardNumber` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `liechtenstein-national-identity-card-number` for every input.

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

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- [Specification](spec/index.md)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
