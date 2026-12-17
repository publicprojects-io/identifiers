# PublicProjects.RomaniaCodNumericPersonal

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.RomaniaCodNumericPersonal
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
RomaniaCodNumericPersonal.Validate("1800101221144"); // null
RomaniaCodNumericPersonal.IsValid("1800101221144"); // true

// A malformed value fails with the rule it broke.
RomaniaCodNumericPersonal.Validate("\u00a7800101221144"); // RomaniaCodNumericPersonalError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1800101221144";
if (RomaniaCodNumericPersonal.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(RomaniaCodNumericPersonal.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(RomaniaCodNumericPersonalError error) => error switch
{
        RomaniaCodNumericPersonalError.Characters => "This number contains characters that are not allowed.",
        RomaniaCodNumericPersonalError.Length => "This number has the wrong number of characters.",
        RomaniaCodNumericPersonalError.Checksum => "This number looks mistyped: its check digit does not match.",
        RomaniaCodNumericPersonalError.Date => "The date of birth in this number is not a real date.",
        RomaniaCodNumericPersonalError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = RomaniaCodNumericPersonal.Validate("\u00a7800101221144");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(RomaniaCodNumericPersonal id) => $"stored {id.Value.Length} characters";

var id = RomaniaCodNumericPersonal.Parse("1800101221144");
Assert.Equal("1800101221144", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1800101221144", RomaniaCodNumericPersonal.Compact("1800101221144"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1800101221144", "\u00a7800101221144", ""];
var accepted = inputs.Where(RomaniaCodNumericPersonal.IsValid).ToArray();
Assert.Equal(new[] { "1800101221144" }, accepted);

var problems = inputs.Select(RomaniaCodNumericPersonal.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<RomaniaCodNumericPersonalException>(() => RomaniaCodNumericPersonal.Parse("\u00a7800101221144"));
Assert.Equal(RomaniaCodNumericPersonalError.Characters, thrown.Error);
Assert.False(RomaniaCodNumericPersonal.TryParse("\u00a7800101221144", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `null` |
| `1800101221145` | `RomaniaCodNumericPersonalError.Checksum` |
| `1800101991144` | `RomaniaCodNumericPersonalError.Structure` |
| `1800231221144` | `RomaniaCodNumericPersonalError.Date` |
| `180010122114` | `RomaniaCodNumericPersonalError.Length` |
| `180010122114x` | `RomaniaCodNumericPersonalError.Characters` |
| `5000229510010` | `null` |
| `7990229010012` | `null` |
| `1800101010041` | `null` |
| `0800101221144` | `RomaniaCodNumericPersonalError.Structure` |
| `1800101471144` | `RomaniaCodNumericPersonalError.Structure` |
| `3000229010010` | `RomaniaCodNumericPersonalError.Date` |
| `§800101221144` | `RomaniaCodNumericPersonalError.Characters` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `RomaniaCodNumericPersonalError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `RomaniaCodNumericPersonalError.Length` | too few or too many characters once separators are removed | `180010122114` |
| `RomaniaCodNumericPersonalError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `RomaniaCodNumericPersonalError.Date` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `RomaniaCodNumericPersonalError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RomaniaCodNumericPersonal.Validate(string) : RomaniaCodNumericPersonalError?` | Check a value; on failure, name the rule it broke. |
| `RomaniaCodNumericPersonal.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `RomaniaCodNumericPersonal.Compact(string) : string` | The normalized form that is validated and stored. |
| `RomaniaCodNumericPersonal` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `RomaniaCodNumericPersonalError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `RomaniaCodNumericPersonal.Describe(RomaniaCodNumericPersonalError) : string` | A fixed description of each error kind. |
| `RomaniaCodNumericPersonalException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
