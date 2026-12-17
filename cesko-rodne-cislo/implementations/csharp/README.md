# PublicProjects.CeskoRodneCislo

Validate the **Birth Number / National Identification Number** of **Czech Republic** — Rodné číslo (RČ) (Česko) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`cesko-rodne-cislo`](https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

**Where to find it:** Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

| | |
|---|---|
| Country | Czech Republic (Česko), ISO 3166 code `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.CeskoRodneCislo
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
CeskoRodneCislo.Validate("736028/5163"); // null
CeskoRodneCislo.IsValid("736028/5163"); // true

// A malformed value fails with the rule it broke.
CeskoRodneCislo.Validate("\u00a736028/5163"); // CeskoRodneCisloError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "736028/5163";
if (CeskoRodneCislo.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(CeskoRodneCislo.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(CeskoRodneCisloError error) => error switch
{
        CeskoRodneCisloError.Characters => "This number contains characters that are not allowed.",
        CeskoRodneCisloError.Length => "This number has the wrong number of characters.",
        CeskoRodneCisloError.Checksum => "This number looks mistyped: its check digit does not match.",
        CeskoRodneCisloError.Date => "The date of birth in this number is not a real date.",
        CeskoRodneCisloError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = CeskoRodneCislo.Validate("\u00a736028/5163");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(CeskoRodneCislo id) => $"stored {id.Value.Length} characters";

var id = CeskoRodneCislo.Parse("736028/5163");
Assert.Equal("7360285163", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("7360285163", CeskoRodneCislo.Compact("736028/5163"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["736028/5163", "\u00a736028/5163", ""];
var accepted = inputs.Where(CeskoRodneCislo.IsValid).ToArray();
Assert.Equal(new[] { "736028/5163" }, accepted);

var problems = inputs.Select(CeskoRodneCislo.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<CeskoRodneCisloException>(() => CeskoRodneCislo.Parse("\u00a736028/5163"));
Assert.Equal(CeskoRodneCisloError.Characters, thrown.Error);
Assert.False(CeskoRodneCislo.TryParse("\u00a736028/5163", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `736028/5163` | `null` |
| `710319/2745` | `null` |
| `535319/123` | `null` |
| `710319/2746` | `CeskoRodneCisloError.Checksum` |
| `711319/2745` | `CeskoRodneCisloError.Date` |
| `710319/123` | `CeskoRodneCisloError.Structure` |
| `71031927` | `CeskoRodneCisloError.Length` |
| `530101/123` | `null` |
| `540101/123` | `CeskoRodneCisloError.Structure` |
| `047101/0012` | `null` |
| `800101/0040` | `null` |
| `010229/0016` | `CeskoRodneCisloError.Date` |
| `736028/5164` | `CeskoRodneCisloError.Checksum` |
| `§36028/5163` | `CeskoRodneCisloError.Characters` |

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `CeskoRodneCisloError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `CeskoRodneCisloError.Length` | too few or too many characters once separators are removed | `71031927` |
| `CeskoRodneCisloError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `CeskoRodneCisloError.Date` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `CeskoRodneCisloError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CeskoRodneCislo.Validate(string) : CeskoRodneCisloError?` | Check a value; on failure, name the rule it broke. |
| `CeskoRodneCislo.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `CeskoRodneCislo.Compact(string) : string` | The normalized form that is validated and stored. |
| `CeskoRodneCislo` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `CeskoRodneCisloError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `CeskoRodneCislo.Describe(CeskoRodneCisloError) : string` | A fixed description of each error kind. |
| `CeskoRodneCisloException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `cesko-rodne-cislo` for every input.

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- [Specification](spec/index.md)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
