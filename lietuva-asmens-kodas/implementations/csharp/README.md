# PublicProjects.LietuvaAsmensKodas

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.LietuvaAsmensKodas
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
LietuvaAsmensKodas.Validate("33309240064"); // null
LietuvaAsmensKodas.IsValid("33309240064"); // true

// A malformed value fails with the rule it broke.
LietuvaAsmensKodas.Validate("\u00a73309240064"); // LietuvaAsmensKodasError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "33309240064";
if (LietuvaAsmensKodas.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(LietuvaAsmensKodas.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(LietuvaAsmensKodasError error) => error switch
{
        LietuvaAsmensKodasError.Characters => "This number contains characters that are not allowed.",
        LietuvaAsmensKodasError.Length => "This number has the wrong number of characters.",
        LietuvaAsmensKodasError.Checksum => "This number looks mistyped: its check digit does not match.",
        LietuvaAsmensKodasError.Date => "The date of birth in this number is not a real date.",
        LietuvaAsmensKodasError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = LietuvaAsmensKodas.Validate("\u00a73309240064");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(LietuvaAsmensKodas id) => $"stored {id.Value.Length} characters";

var id = LietuvaAsmensKodas.Parse("33309240064");
Assert.Equal("33309240064", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("33309240064", LietuvaAsmensKodas.Compact("33309240064"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["33309240064", "\u00a73309240064", ""];
var accepted = inputs.Where(LietuvaAsmensKodas.IsValid).ToArray();
Assert.Equal(new[] { "33309240064" }, accepted);

var problems = inputs.Select(LietuvaAsmensKodas.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<LietuvaAsmensKodasException>(() => LietuvaAsmensKodas.Parse("\u00a73309240064"));
Assert.Equal(LietuvaAsmensKodasError.Characters, thrown.Error);
Assert.False(LietuvaAsmensKodas.TryParse("\u00a73309240064", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `null` |
| `39001010841` | `null` |
| `39001010590` | `null` |
| `3900101000` | `LietuvaAsmensKodasError.Length` |
| `3900101000x` | `LietuvaAsmensKodasError.Characters` |
| `03309240064` | `LietuvaAsmensKodasError.Structure` |
| `33319240064` | `LietuvaAsmensKodasError.Date` |
| `13309240064` | `LietuvaAsmensKodasError.Checksum` |
| `§3309240064` | `LietuvaAsmensKodasError.Characters` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LietuvaAsmensKodasError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `LietuvaAsmensKodasError.Length` | too few or too many characters once separators are removed | `3900101000` |
| `LietuvaAsmensKodasError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `LietuvaAsmensKodasError.Date` | the embedded date of birth is not a real calendar date | `33319240064` |
| `LietuvaAsmensKodasError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LietuvaAsmensKodas.Validate(string) : LietuvaAsmensKodasError?` | Check a value; on failure, name the rule it broke. |
| `LietuvaAsmensKodas.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `LietuvaAsmensKodas.Compact(string) : string` | The normalized form that is validated and stored. |
| `LietuvaAsmensKodas` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `LietuvaAsmensKodasError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `LietuvaAsmensKodas.Describe(LietuvaAsmensKodasError) : string` | A fixed description of each error kind. |
| `LietuvaAsmensKodasException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
