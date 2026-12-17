# @publicprojects/sakartvelo-piradi-nomeri-with-typescript

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) — in TypeScript.

- No runtime dependencies; works in Node.js, Deno, Bun and browsers.
- One function to check a value, one class to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The TypeScript twin of the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/sakartvelo-piradi-nomeri-with-typescript
```

The package is an ES module with type declarations. It needs Node.js 20 or later, or any modern
browser or runtime.

## Quick start

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

// A well-formed value passes.
assert.deepEqual(validate("01001012345"), { valid: true });
assert.equal(isValid("01001012345"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§1001012345"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```ts
import assert from "node:assert/strict";
import { validate } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

const typed = "01001012345";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```ts
import assert from "node:assert/strict";
import { validate, type ErrorKind } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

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

const result = validate("§1001012345");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```ts
import assert from "node:assert/strict";
import { SakartveloPiradiNomeri } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

function record(id: SakartveloPiradiNomeri): string {
    return `stored ${id.value.length} characters`;
}

const id = SakartveloPiradiNomeri.parse("01001012345");
assert.equal(id.value, "01001012345");
assert.equal(record(id), "stored 11 characters");
```

### 4. Normalize before storing

```ts
import assert from "node:assert/strict";
import { compact } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

assert.equal(compact("01001012345"), "01001012345");
```

### 5. Check many values at once

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

const inputs = ["01001012345", "§1001012345", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["01001012345"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```ts
import assert from "node:assert/strict";
import { SakartveloPiradiNomeri, IdentifierError } from "@publicprojects/sakartvelo-piradi-nomeri-with-typescript";

try {
    SakartveloPiradiNomeri.parse("§1001012345");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(SakartveloPiradiNomeri.tryParse("§1001012345"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01001012345` | `{ valid: true }` |
| `0100101234` | `{ valid: false, error: "Length" }` |
| `§1001012345` | `{ valid: false, error: "Characters" }` |

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Validation rules

Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1001012345` |
| `"Length"` | too few or too many characters once separators are removed | `0100101234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Export | Purpose |
|---|---|
| `validate(value: string): ValidationResult` | Check a value; on failure, name the rule it broke. |
| `isValid(value: string): boolean` | Check a value when only yes or no matters. |
| `compact(value: string): string` | The normalized form that is validated and stored. |
| `SakartveloPiradiNomeri` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `sakartvelo-piradi-nomeri` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
