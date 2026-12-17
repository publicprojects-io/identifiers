# @publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in TypeScript.

- No runtime dependencies; works in Node.js, Deno, Bun and browsers.
- One function to check a value, one class to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The TypeScript twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript
```

The package is an ES module with type declarations. It needs Node.js 20 or later, or any modern
browser or runtime.

## Quick start

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

// A well-formed value passes.
assert.deepEqual(validate("31234567890123"), { valid: true });
assert.equal(isValid("31234567890123"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§1234567890123"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```ts
import assert from "node:assert/strict";
import { validate } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

const typed = "31234567890123";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```ts
import assert from "node:assert/strict";
import { validate, type ErrorKind } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

function message(error: ErrorKind): string {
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

const result = validate("§1234567890123");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```ts
import assert from "node:assert/strict";
import { OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

function record(id: OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami): string {
    return `stored ${id.value.length} characters`;
}

const id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("31234567890123");
assert.equal(id.value, "31234567890123");
assert.equal(record(id), "stored 14 characters");
```

### 4. Normalize before storing

```ts
import assert from "node:assert/strict";
import { compact } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

assert.equal(compact("31234567890123"), "31234567890123");
```

### 5. Check many values at once

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

const inputs = ["31234567890123", "§1234567890123", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["31234567890123"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```ts
import assert from "node:assert/strict";
import { OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami, IdentifierError } from "@publicprojects/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-typescript";

try {
    OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.parse("§1234567890123");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.tryParse("§1234567890123"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `{ valid: true }` |
| `3123456789012` | `{ valid: false, error: "Length" }` |
| `01234567890123` | `{ valid: false, error: "Structure" }` |
| `§1234567890123` | `{ valid: false, error: "Characters" }` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `"Length"` | too few or too many characters once separators are removed | `3123456789012` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Export | Purpose |
|---|---|
| `validate(value: string): ValidationResult` | Check a value; on failure, name the rule it broke. |
| `isValid(value: string): boolean` | Check a value when only yes or no matters. |
| `compact(value: string): string` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
| `ErrorKind` | `"Characters" \| "Length" \| "Checksum" \| "Date" \| "Structure"`. |
| `IdentifierError` | Thrown by `parse`; `kind` names the rule, `message` describes it. |
| `ERROR_MESSAGES` | The description of each `ErrorKind`. |


Every function throws a `TypeError` when given something that is not a string: that is a
programming error, not invalid data. Full documentation is in the TSDoc comments in
[src/index.ts](src/index.ts).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the TSDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`
  and the other strictest TypeScript checks.
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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
pnpm install
pnpm test            # Vitest: unit tests, worked examples and the README examples
pnpm run typecheck   # tsc with the strictest settings
pnpm run build       # emit dist/
```

## References

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
