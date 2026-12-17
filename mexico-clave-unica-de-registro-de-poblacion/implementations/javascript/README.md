# @publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("GODE561231HDFRRN00"), { valid: true });
assert.equal(isValid("GODE561231HDFRRN00"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§ODE561231HDFRRN00"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

const typed = "GODE561231HDFRRN00";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

/** @typedef {import("@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript").ErrorKind} ErrorKind */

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

const result = validate("§ODE561231HDFRRN00");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { MexicoClaveUnicaDeRegistroDePoblacion } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

/**
 * @param {MexicoClaveUnicaDeRegistroDePoblacion} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00");
assert.equal(id.value, "GODE561231HDFRRN00");
assert.equal(record(id), "stored 18 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

assert.equal(compact("GODE561231HDFRRN00"), "GODE561231HDFRRN00");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

const inputs = ["GODE561231HDFRRN00", "§ODE561231HDFRRN00", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["GODE561231HDFRRN00"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { MexicoClaveUnicaDeRegistroDePoblacion, IdentifierError } from "@publicprojects/mexico-clave-unica-de-registro-de-poblacion-with-javascript";

try {
    MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(MexicoClaveUnicaDeRegistroDePoblacion.tryParse("§ODE561231HDFRRN00"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `{ valid: true }` |
| `HEGG560427MVZRRL04` | `{ valid: true }` |
| `GODE561231HDFRRN0` | `{ valid: false, error: "Length" }` |
| `0ODE561231HDFRRN00` | `{ valid: false, error: "Structure" }` |
| `GODE560231HDFRRN00` | `{ valid: false, error: "Date" }` |
| `AODE561231HDFRRN00` | `{ valid: false, error: "Checksum" }` |
| `GODE560229XDFRRN04` | `{ valid: true }` |
| `GODE561231ÑDFRRN00` | `{ valid: false, error: "Structure" }` |
| `GODE561231ZDFRRN00` | `{ valid: false, error: "Structure" }` |
| `§ODE561231HDFRRN00` | `{ valid: false, error: "Characters" }` |

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `"Length"` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `"Date"` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `"Checksum"` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `MexicoClaveUnicaDeRegistroDePoblacion` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `mexico-clave-unica-de-registro-de-poblacion` for every input.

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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
