# @publicprojects/costa-rica-cedula-de-identidad-with-typescript

Validate the **Identity Card Number** of **Costa Rica** — Cédula de Identidad (Cédula de Persona Física) (Costa Rica) — in TypeScript.

- No runtime dependencies; works in Node.js, Deno, Bun and browsers.
- One function to check a value, one class to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The TypeScript twin of the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

| | |
|---|---|
| Country | Costa Rica, ISO 3166 code `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/costa-rica-cedula-de-identidad-with-typescript
```

The package is an ES module with type declarations. It needs Node.js 20 or later, or any modern
browser or runtime.

## Quick start

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

// A well-formed value passes.
assert.deepEqual(validate("1-0613-0584"), { valid: true });
assert.equal(isValid("1-0613-0584"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§-0613-0584"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```ts
import assert from "node:assert/strict";
import { validate } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

const typed = "1-0613-0584";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```ts
import assert from "node:assert/strict";
import { validate, type ErrorKind } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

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

const result = validate("§-0613-0584");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```ts
import assert from "node:assert/strict";
import { CostaRicaCedulaDeIdentidad } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

function record(id: CostaRicaCedulaDeIdentidad): string {
    return `stored ${id.value.length} characters`;
}

const id = CostaRicaCedulaDeIdentidad.parse("1-0613-0584");
assert.equal(id.value, "106130584");
assert.equal(record(id), "stored 9 characters");
```

### 4. Normalize before storing

```ts
import assert from "node:assert/strict";
import { compact } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

assert.equal(compact("1-0613-0584"), "106130584");
```

### 5. Check many values at once

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

const inputs = ["1-0613-0584", "§-0613-0584", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["1-0613-0584"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```ts
import assert from "node:assert/strict";
import { CostaRicaCedulaDeIdentidad, IdentifierError } from "@publicprojects/costa-rica-cedula-de-identidad-with-typescript";

try {
    CostaRicaCedulaDeIdentidad.parse("§-0613-0584");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(CostaRicaCedulaDeIdentidad.tryParse("§-0613-0584"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-0613-0584` | `{ valid: true }` |
| `1-613-584` | `{ valid: true }` |
| `0106130584` | `{ valid: true }` |
| `0006130584` | `{ valid: false, error: "Structure" }` |
| `10613058` | `{ valid: false, error: "Length" }` |
| `§-0613-0584` | `{ valid: false, error: "Characters" }` |

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Validation rules

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-0613-0584` |
| `"Length"` | too few or too many characters once separators are removed | `10613058` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0006130584` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Export | Purpose |
|---|---|
| `validate(value: string): ValidationResult` | Check a value; on failure, name the rule it broke. |
| `isValid(value: string): boolean` | Check a value when only yes or no matters. |
| `compact(value: string): string` | The normalized form that is validated and stored. |
| `CostaRicaCedulaDeIdentidad` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `costa-rica-cedula-de-identidad` for every input.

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

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- [Specification](spec/index.md)
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
