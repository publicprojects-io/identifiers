# @publicprojects/romania-cod-numeric-personal-with-javascript

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/romania-cod-numeric-personal-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("1800101221144"), { valid: true });
assert.equal(isValid("1800101221144"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§800101221144"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

const typed = "1800101221144";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

/** @typedef {import("@publicprojects/romania-cod-numeric-personal-with-javascript").ErrorKind} ErrorKind */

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

const result = validate("§800101221144");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { RomaniaCodNumericPersonal } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

/**
 * @param {RomaniaCodNumericPersonal} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = RomaniaCodNumericPersonal.parse("1800101221144");
assert.equal(id.value, "1800101221144");
assert.equal(record(id), "stored 13 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

assert.equal(compact("1800101221144"), "1800101221144");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

const inputs = ["1800101221144", "§800101221144", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["1800101221144"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { RomaniaCodNumericPersonal, IdentifierError } from "@publicprojects/romania-cod-numeric-personal-with-javascript";

try {
    RomaniaCodNumericPersonal.parse("§800101221144");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(RomaniaCodNumericPersonal.tryParse("§800101221144"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `{ valid: true }` |
| `1800101221145` | `{ valid: false, error: "Checksum" }` |
| `1800101991144` | `{ valid: false, error: "Structure" }` |
| `1800231221144` | `{ valid: false, error: "Date" }` |
| `180010122114` | `{ valid: false, error: "Length" }` |
| `180010122114x` | `{ valid: false, error: "Characters" }` |
| `5000229510010` | `{ valid: true }` |
| `7990229010012` | `{ valid: true }` |
| `1800101010041` | `{ valid: true }` |
| `0800101221144` | `{ valid: false, error: "Structure" }` |
| `1800101471144` | `{ valid: false, error: "Structure" }` |
| `3000229010010` | `{ valid: false, error: "Date" }` |
| `§800101221144` | `{ valid: false, error: "Characters" }` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `"Length"` | too few or too many characters once separators are removed | `180010122114` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `"Date"` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `"Checksum"` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
