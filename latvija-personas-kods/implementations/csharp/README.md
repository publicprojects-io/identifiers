# PublicProjects.LatvijaPersonasKods

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.LatvijaPersonasKods
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
LatvijaPersonasKods.Validate("161175-19997"); // null
LatvijaPersonasKods.IsValid("161175-19997"); // true

// A malformed value fails with the rule it broke.
LatvijaPersonasKods.Validate("\u00a761175-19997"); // LatvijaPersonasKodsError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "161175-19997";
if (LatvijaPersonasKods.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(LatvijaPersonasKods.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(LatvijaPersonasKodsError error) => error switch
{
        LatvijaPersonasKodsError.Characters => "This number contains characters that are not allowed.",
        LatvijaPersonasKodsError.Length => "This number has the wrong number of characters.",
        LatvijaPersonasKodsError.Checksum => "This number looks mistyped: its check digit does not match.",
        LatvijaPersonasKodsError.Date => "The date of birth in this number is not a real date.",
        LatvijaPersonasKodsError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = LatvijaPersonasKods.Validate("\u00a761175-19997");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(LatvijaPersonasKods id) => $"stored {id.Value.Length} characters";

var id = LatvijaPersonasKods.Parse("161175-19997");
Assert.Equal("16117519997", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("16117519997", LatvijaPersonasKods.Compact("161175-19997"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["161175-19997", "\u00a761175-19997", ""];
var accepted = inputs.Where(LatvijaPersonasKods.IsValid).ToArray();
Assert.Equal(new[] { "161175-19997" }, accepted);

var problems = inputs.Select(LatvijaPersonasKods.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<LatvijaPersonasKodsException>(() => LatvijaPersonasKods.Parse("\u00a761175-19997"));
Assert.Equal(LatvijaPersonasKodsError.Characters, thrown.Error);
Assert.False(LatvijaPersonasKods.TryParse("\u00a761175-19997", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `null` |
| `32123456789` | `null` |
| `161175-19998` | `LatvijaPersonasKodsError.Checksum` |
| `311175-19997` | `LatvijaPersonasKodsError.Date` |
| `161175-39997` | `LatvijaPersonasKodsError.Structure` |
| `161175-1999` | `LatvijaPersonasKodsError.Length` |
| `161175-1999x` | `LatvijaPersonasKodsError.Characters` |
| `32009999999` | `null` |
| `290200-20017` | `null` |
| `290200-00017` | `LatvijaPersonasKodsError.Date` |
| `§61175-19997` | `LatvijaPersonasKodsError.Characters` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LatvijaPersonasKodsError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `LatvijaPersonasKodsError.Length` | too few or too many characters once separators are removed | `161175-1999` |
| `LatvijaPersonasKodsError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `LatvijaPersonasKodsError.Date` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `LatvijaPersonasKodsError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LatvijaPersonasKods.Validate(string) : LatvijaPersonasKodsError?` | Check a value; on failure, name the rule it broke. |
| `LatvijaPersonasKods.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `LatvijaPersonasKods.Compact(string) : string` | The normalized form that is validated and stored. |
| `LatvijaPersonasKods` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `LatvijaPersonasKodsError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `LatvijaPersonasKods.Describe(LatvijaPersonasKodsError) : string` | A fixed description of each error kind. |
| `LatvijaPersonasKodsException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
