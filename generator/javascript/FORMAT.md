# JavaScript validator definitions

`<crate>/defs/javascript.js` are the vanilla JavaScript twins of `<crate>/defs/rust.rs` (and
of `<crate>/defs/typescript.ts`, from which they were first derived by stripping the types): one
section per Rust section, same order, same `// ==== name` header.
`generate_javascript.py` takes each package's names, documentation, example, compaction note and
worked examples from the **Rust** def, so the languages cannot drift; from the JavaScript def it
takes only the code and the extra tests. The section's code is pasted into `src/index.js` after
the public API. Types are JSDoc comments, checked by `tsc --checkJs --strict` in `check.sh`.

## Section shape

```js
// ==== nhs-number
function validateCompact(s) {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    const d = digitsOf(s);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    const remainder = weightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    const check = remainder === 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if (check === 10 || check !== d[9]) return "Checksum";
    return null;
}
// TESTS
test("rejects a wrong check digit", () => {
    // The last digit is one more than the check digit.
    assert.deepEqual(validate("9434765918"), { valid: false, error: "Checksum" });
});
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `function validateCompact(s)` returns `null` when valid, otherwise `"Characters"`, `"Length"`,
  `"Checksum"`, `"Date"` or `"Structure"` — exactly what the Rust `validate_compact` returns for
  the same input, for **every** input including non-ASCII and lone surrogates; it must never
  throw. `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `function compact(value)` with identical results;
  the generator renames it (and its calls) to `compactUnchecked`. The generator adds the standard
  JSDoc to `validateCompact` and `compact` when the def has none above them.
- Other private helpers keep their Rust meaning, in camelCase (`baltic_check` -> `balticCheck`),
  with a JSDoc block that has `@param {type} name` and `@returns {type}` tags. A Rust `pub fn`
  (`luhn_check_passes`) becomes an `export function` (`luhnCheckPasses`) whose JSDoc carries
  `@param {type} name - text`, `@returns {type} text` and `@throws`: the generator turns those
  tags into the declaration in `src/index.d.ts`, so they are required.
- A typed local arrow function gets a `/** @type {(c: string) => number} */` line above it; a
  `let` without an initializer needs no annotation.
- Shared helpers (from `generator/javascript/helpers.js`, copied in as needed): `stripSeparators,
  isDigits, isUpper, isUpperAlnum, checkDigits (s, lengths array; returns an ErrorKind or null),
  digitsOf (number[]), number (saturating at 2^64), field (saturating at 2^32 - 1), weightedSum,
  modulo (string, number), luhnValid, verhoeffValid, isCalendarDate, isMonthDay`.
- JavaScript strings are UTF-16, like TypeScript's and Java's: the TypeScript def is the easiest
  source. Rust `s.len()` after an ASCII check is `s.length`; `s.chars().count()` is
  `[...s].length`; byte `b[i]` is `s[i]` or `s.charCodeAt(i)`; `rem_euclid(n)` is
  `((x % n) + n) % n`. Numbers are exact up to 2^53, enough for every Rust `u64` used here.
- The code must pass `tsc --checkJs --strict` with `noUncheckedIndexedAccess`,
  `noUnusedLocals`, `noUnusedParameters`, `noImplicitReturns` and
  `exactOptionalPropertyTypes`: `d[9]` is `number | undefined`, so compare it with `===` or use
  `d[i] ?? 0` for arithmetic.
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment.
- Tests after `// TESTS` are `node:test` `test(...)` calls inside a generated `describe` in
  `test/index.test.js`, which imports `assert` from `node:assert/strict` and every export of the
  package. Write results as `{ valid: true }` or `{ valid: false, error: "Kind" }` with
  `assert.deepEqual`. Port every Rust test in the section, with its comments.
- Four spaces of indentation, double quotes, semicolons.

## Workflow

```sh
python3 -I generator/javascript/generate_javascript.py <slug-or-crate>...  # writes <crate>/implementations/javascript/
generator/javascript/check.sh $(python3 -I generator/lang_common.py javascript 1-europe.rs)
python3 -I generator/difftest_langs.py --lang javascript --work javascript-1 <slug-or-crate>...
```

`check.sh` uses TypeScript and `@types/node` from `$JS_TOOLS/node_modules` when set, otherwise it
installs them into a temporary directory for the run. The packages themselves have no
dependencies of any kind.
