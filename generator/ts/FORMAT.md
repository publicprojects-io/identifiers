# TypeScript validator definitions

`<crate>/defs/typescript.ts` are the TypeScript twins of `<crate>/defs/rust.rs`: one section per
Rust section, same order, same `// ==== name` header. `generate_ts.py` takes each package's
names, documentation, example, compaction note and worked examples from the **Rust** def (so the
two languages cannot drift); from the TypeScript def it takes only the code and extra tests.

## Section shape

```ts
// ==== nhs-number
function validateCompact(s: string): ErrorKind | null {
    // Ten digits; check_digits reports Characters before Length.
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
    expect(validate("9434765918")).toEqual({ valid: false, error: "Checksum" });
});
```

Rules:

- Only the `// ==== name` line is needed as a header (no SHARED/COMPACT/EXAMPLE lines: they
  come from the Rust def).
- `validateCompact(s: string): ErrorKind | null` returns `null` when valid, otherwise one of
  `"Characters" | "Length" | "Checksum" | "Date" | "Structure"` — exactly what the Rust
  `validate_compact` returns for the same input, for **every** input including non-ASCII.
- A Rust section that defines `fn compact` gets a TypeScript `function compact(value: string): string`
  with identical results. Other private helpers keep their Rust meaning, in camelCase
  (`baltic_check` -> `balticCheck`). A Rust `pub fn` (e.g. `luhn_check_passes`) becomes an
  `export function` (`luhnCheckPasses`) with a TSDoc comment.
- Use only these shared helpers (from `generator/ts/helpers.ts`, copied into each package as
  needed): `stripSeparators, isDigits, isUpper, isUpperAlnum, checkDigits, digitsOf, number,
  field, weightedSum, modulo, luhnValid, verhoeffValid, isCalendarDate, isMonthDay`. They mirror
  the Rust helpers of the same (snake_case) name.
- Rust `?` on `check_digits` becomes `const e = checkDigits(...); if (e) return e;`.
- Rust `s.len()`: the value is ASCII by that point in every validator, so `s.length` is the same.
  Rust `s.chars().count()` becomes `[...s].length`. Rust `rem_euclid(n)` becomes
  `((x % n) + n) % n`. Rust `u64` arithmetic stays exact in JavaScript numbers for these sizes.
- Rust byte indexing `b[i]` becomes `s[i]` (a one-character string) or `s.charCodeAt(i)`.
- Carry over every explanatory `//` comment from the Rust section, adapted to TypeScript.
- Never write a helper name followed by `(` inside a comment (the generator detects helper
  use by that pattern, comments excluded, but keep comments clean anyway).
- Tests after `// TESTS` use Vitest's `test` and `expect`; results are written as
  `{ valid: true }` or `{ valid: false, error: "Kind" }`. Port every Rust test in the section.
- Code must compile under `strict`, `noUnusedLocals`, `noUnusedParameters`,
  `noImplicitReturns`, `noFallthroughCasesInSwitch`, `exactOptionalPropertyTypes` and
  `noUncheckedIndexedAccess`. With `noUncheckedIndexedAccess`, `d[9]` has type
  `number | undefined`: comparing it with `===` is fine; for arithmetic use a typed local,
  e.g. `const first = d[0] ?? 0;`. Same for `s[i]` (`string | undefined`).
- Four spaces of indentation, double quotes, semicolons.
