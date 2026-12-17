# C# validator definitions

`<crate>/defs/csharp.cs` are the C# twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/typescript.ts`): one section per Rust section, same order, same `// ==== name` header.
`generate_csharp.py` takes each package's names, documentation, example, compaction note and
worked examples from the **Rust** def, so the languages cannot drift; from the C# def it takes
only the code and the extra tests. The section's code is pasted inside the identifier's
`public readonly struct`, so every function is a `private static` member.

## Section shape

```csharp
// ==== nhs-number
private static E? ValidateCompact(string s)
{
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    var check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued.
    if (check == 10 || check != d[9])
    {
        return E.Checksum;
    }
    return null;
}
// TESTS
/// <summary>Rejects a wrong check digit.</summary>
[Fact]
public void RejectsAWrongCheckDigit()
{
    // The last digit is one more than the check digit.
    Assert.Equal(E.Checksum, Id.Validate("9434765918"));
    // A valid number.
    Assert.Null(Id.Validate("9434765919"));
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- `private static E? ValidateCompact(string s)` returns `null` when valid, otherwise
  `E.Characters`, `E.Length`, `E.Checksum`, `E.Date` or `E.Structure` (`E` is an alias of the
  package's error enum) — exactly what the Rust `validate_compact` returns for the same input,
  for **every** input including non-ASCII. `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets `private static string CompactUnchecked(string value)`
  with identical results (input is never null). Other private helpers keep their Rust meaning, in
  PascalCase (`baltic_check` -> `BalticCheck`), as `private static`. A Rust `pub fn`
  (`luhn_check_passes`) becomes a `public static` method (`LuhnCheckPasses`) with an XML doc
  comment (`/// <summary>`, `<param>`, `<returns>`): public members without docs fail the build.
- Shared helpers (from `generator/csharp/helpers.cs`, copied in as needed): `StripSeparators,
  IsDigits, IsUpper, IsUpperAlnum, CheckDigits (params int[] lengths, returns E?), DigitsOf
  (int[]), Number (long), Field (int), WeightedSum (int[], int[]), Modulo (string, int),
  LuhnValid, VerhoeffValid, IsCalendarDate, IsMonthDay`.
- C# strings are UTF-16, like JavaScript's: the TypeScript port is usually the easiest source.
  Rust `s.len()` after an ASCII check is `s.Length`; Rust `s.chars().count()` is the number of
  Unicode scalar values (`s.EnumerateRunes().Count()`). Rust byte `b[i]` is `s[i]` (a `char`).
  Rust `rem_euclid(n)` is `((x % n) + n) % n`. Use `long` where a Rust `u64` value can exceed
  `int`. Ranges `s[a..b]` and `s.Substring` are fine after a length check.
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment.
- Code must compile with `Nullable` enabled, warnings as errors and the `latest-recommended`
  analyzers (for example: use `string.Equals(..., StringComparison.Ordinal)` or `==`, not
  culture-sensitive comparisons; `s.StartsWith('0')` with a char; `s.Contains(c)` with a char;
  `CultureInfo.InvariantCulture` for any formatting; no unused locals or parameters).
- Tests after `// TESTS` are xUnit `[Fact]` methods inside the generated test class, which has
  `using E = <error enum>` and `using Id = <identifier struct>`. Write results as
  `Assert.Null(Id.Validate(...))` and `Assert.Equal(E.Kind, Id.Validate(...))`; a custom compact
  is tested through `Id.Compact(...)`. Port every Rust test in the section, with its comments.
  Name methods in PascalCase after the Rust test names; do not use the generated names
  `ExampleIsValid`, `WorkedExamples`, `CompactIsIdempotent`, `NeverThrows`,
  `ErrorsDoNotEchoInput`.
- Four spaces of indentation, Allman braces, braces on every `if`.

## Workflow

```sh
python3 -I generator/csharp/generate_csharp.py <slug-or-crate>...      # writes <crate>/implementations/csharp/
generator/csharp/check.sh $(python3 -I generator/lang_common.py csharp 1-europe.rs)
python3 -I generator/difftest_langs.py --lang csharp --work csharp-1 <slug-or-crate>...
```
