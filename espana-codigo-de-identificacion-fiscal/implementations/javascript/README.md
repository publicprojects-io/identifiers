# @publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("12345678Z"), { valid: true });
assert.equal(isValid("12345678Z"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§2345678Z"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

const typed = "12345678Z";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

/** @typedef {import("@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript").ErrorKind} ErrorKind */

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

const result = validate("§2345678Z");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { EspanaCodigoDeIdentificacionFiscal } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

/**
 * @param {EspanaCodigoDeIdentificacionFiscal} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = EspanaCodigoDeIdentificacionFiscal.parse("12345678Z");
assert.equal(id.value, "12345678Z");
assert.equal(record(id), "stored 9 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

assert.equal(compact("12345678Z"), "12345678Z");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

const inputs = ["12345678Z", "§2345678Z", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["12345678Z"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { EspanaCodigoDeIdentificacionFiscal, IdentifierError } from "@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript";

try {
    EspanaCodigoDeIdentificacionFiscal.parse("§2345678Z");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(EspanaCodigoDeIdentificacionFiscal.tryParse("§2345678Z"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `{ valid: true }` |
| `00000000T` | `{ valid: true }` |
| `00000022E` | `{ valid: true }` |
| `12345678A` | `{ valid: false, error: "Checksum" }` |
| `12345678U` | `{ valid: false, error: "Checksum" }` |
| `1234567Z` | `{ valid: false, error: "Length" }` |
| `12345678z` | `{ valid: false, error: "Characters" }` |
| `X2345678Z` | `{ valid: false, error: "Structure" }` |
| `99111222J` | `{ valid: true }` |
| `99111222M` | `{ valid: false, error: "Checksum" }` |
| `§2345678Z` | `{ valid: false, error: "Characters" }` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `"Length"` | too few or too many characters once separators are removed | `1234567Z` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `"Checksum"` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `EspanaCodigoDeIdentificacionFiscal` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
