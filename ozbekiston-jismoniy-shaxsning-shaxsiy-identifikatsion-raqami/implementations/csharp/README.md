# PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate("31234567890123"); // null
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.IsValid("31234567890123"); // true

// A malformed value fails with the rule it broke.
OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate("\u00a71234567890123"); // OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "31234567890123";
if (OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError error) => error switch
{
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Characters => "This number contains characters that are not allowed.",
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Length => "This number has the wrong number of characters.",
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Checksum => "This number looks mistyped: its check digit does not match.",
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Date => "The date of birth in this number is not a real date.",
        OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate("\u00a71234567890123");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami id) => $"stored {id.Value.Length} characters";

var id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Parse("31234567890123");
Assert.Equal("31234567890123", id.Value);
Assert.Equal("stored 14 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("31234567890123", OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Compact("31234567890123"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["31234567890123", "\u00a71234567890123", ""];
var accepted = inputs.Where(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.IsValid).ToArray();
Assert.Equal(new[] { "31234567890123" }, accepted);

var problems = inputs.Select(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiException>(() => OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Parse("\u00a71234567890123"));
Assert.Equal(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Characters, thrown.Error);
Assert.False(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.TryParse("\u00a71234567890123", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `null` |
| `3123456789012` | `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Length` |
| `01234567890123` | `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Structure` |
| `§1234567890123` | `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Characters` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Length` | too few or too many characters once separators are removed | `3123456789012` |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Validate(string) : OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError?` | Check a value; on failure, name the rule it broke. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Compact(string) : string` | The normalized form that is validated and stored. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami.Describe(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiError) : string` | A fixed description of each error kind. |
| `OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
