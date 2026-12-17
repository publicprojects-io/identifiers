# @publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in TypeScript.

- No runtime dependencies; works in Node.js, Deno, Bun and browsers.
- One function to check a value, one class to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The TypeScript twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add @publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript
```

The package is an ES module with type declarations. It needs Node.js 20 or later, or any modern
browser or runtime.

## Quick start

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

// A well-formed value passes.
assert.deepEqual(validate("1 01 19800115 12345 6"), { valid: true });
assert.equal(isValid("1 01 19800115 12345 6"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§ 01 19800115 12345 6"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```ts
import assert from "node:assert/strict";
import { validate } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

const typed = "1 01 19800115 12345 6";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```ts
import assert from "node:assert/strict";
import { validate, type ErrorKind } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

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

const result = validate("§ 01 19800115 12345 6");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```ts
import assert from "node:assert/strict";
import { SenegalCarteDIdentiteBiometriqueCedeao } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

function record(id: SenegalCarteDIdentiteBiometriqueCedeao): string {
    return `stored ${id.value.length} characters`;
}

const id = SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6");
assert.equal(id.value, "10119800115123456");
assert.equal(record(id), "stored 17 characters");
```

### 4. Normalize before storing

```ts
import assert from "node:assert/strict";
import { compact } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

assert.equal(compact("1 01 19800115 12345 6"), "10119800115123456");
```

### 5. Check many values at once

```ts
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

const inputs = ["1 01 19800115 12345 6", "§ 01 19800115 12345 6", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["1 01 19800115 12345 6"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```ts
import assert from "node:assert/strict";
import { SenegalCarteDIdentiteBiometriqueCedeao, IdentifierError } from "@publicprojects/senegal-carte-d-identite-biometrique-cedeao-with-typescript";

try {
    SenegalCarteDIdentiteBiometriqueCedeao.parse("§ 01 19800115 12345 6");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(SenegalCarteDIdentiteBiometriqueCedeao.tryParse("§ 01 19800115 12345 6"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `{ valid: true }` |
| `1011980011512345` | `{ valid: false, error: "Length" }` |
| `30119800115123456` | `{ valid: false, error: "Structure" }` |
| `10119800230123456` | `{ valid: false, error: "Date" }` |
| `21420000229000011` | `{ valid: true }` |
| `§ 01 19800115 12345 6` | `{ valid: false, error: "Characters" }` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `"Length"` | too few or too many characters once separators are removed | `1011980011512345` |
| `"Structure"` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `"Date"` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Export | Purpose |
|---|---|
| `validate(value: string): ValidationResult` | Check a value; on failure, name the rule it broke. |
| `isValid(value: string): boolean` | Check a value when only yes or no matters. |
| `compact(value: string): string` | The normalized form that is validated and stored. |
| `SenegalCarteDIdentiteBiometriqueCedeao` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
