# @publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("123-456-32-18"), { valid: true });
assert.equal(isValid("123-456-32-18"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§23-456-32-18"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

const typed = "123-456-32-18";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

/** @typedef {import("@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript").ErrorKind} ErrorKind */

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

const result = validate("§23-456-32-18");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { PolskaNumerIdentyfikacjiPodatkowej } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

/**
 * @param {PolskaNumerIdentyfikacjiPodatkowej} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = PolskaNumerIdentyfikacjiPodatkowej.parse("123-456-32-18");
assert.equal(id.value, "1234563218");
assert.equal(record(id), "stored 10 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

assert.equal(compact("123-456-32-18"), "1234563218");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

const inputs = ["123-456-32-18", "§23-456-32-18", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["123-456-32-18"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { PolskaNumerIdentyfikacjiPodatkowej, IdentifierError } from "@publicprojects/polska-numer-identyfikacji-podatkowej-with-javascript";

try {
    PolskaNumerIdentyfikacjiPodatkowej.parse("§23-456-32-18");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(PolskaNumerIdentyfikacjiPodatkowej.tryParse("§23-456-32-18"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `{ valid: true }` |
| `526-025-02-74` | `{ valid: true }` |
| `526-025-02` | `{ valid: false, error: "Length" }` |
| `0234563218` | `{ valid: false, error: "Checksum" }` |
| `§23-456-32-18` | `{ valid: false, error: "Characters" }` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `"Length"` | too few or too many characters once separators are removed | `526-025-02` |
| `"Checksum"` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `PolskaNumerIdentyfikacjiPodatkowej` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pnpm test   # node --test: unit tests, worked examples and the README examples
```

## References

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
