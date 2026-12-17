# PublicProjects.SverigePersonnummer

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SverigePersonnummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SverigePersonnummer.Validate("811218-9876"); // null
SverigePersonnummer.IsValid("811218-9876"); // true

// A malformed value fails with the rule it broke.
SverigePersonnummer.Validate("\u00a711218-9876"); // SverigePersonnummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "811218-9876";
if (SverigePersonnummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SverigePersonnummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SverigePersonnummerError error) => error switch
{
        SverigePersonnummerError.Characters => "This number contains characters that are not allowed.",
        SverigePersonnummerError.Length => "This number has the wrong number of characters.",
        SverigePersonnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        SverigePersonnummerError.Date => "The date of birth in this number is not a real date.",
        SverigePersonnummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SverigePersonnummer.Validate("\u00a711218-9876");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SverigePersonnummer id) => $"stored {id.Value.Length} characters";

var id = SverigePersonnummer.Parse("811218-9876");
Assert.Equal("8112189876", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("8112189876", SverigePersonnummer.Compact("811218-9876"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["811218-9876", "\u00a711218-9876", ""];
var accepted = inputs.Where(SverigePersonnummer.IsValid).ToArray();
Assert.Equal(new[] { "811218-9876" }, accepted);

var problems = inputs.Select(SverigePersonnummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SverigePersonnummerException>(() => SverigePersonnummer.Parse("\u00a711218-9876"));
Assert.Equal(SverigePersonnummerError.Characters, thrown.Error);
Assert.False(SverigePersonnummer.TryParse("\u00a711218-9876", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `811218-9876` | `null` |
| `811228-9874` | `null` |
| `19811228-9874` | `null` |
| `198112289874` | `null` |
| `198102909874` | `SverigePersonnummerError.Date` |
| `811228-9875` | `SverigePersonnummerError.Checksum` |
| `19810230-9874` | `SverigePersonnummerError.Date` |
| `811228-987` | `SverigePersonnummerError.Length` |
| `81122x-9874` | `SverigePersonnummerError.Characters` |
| `811218+9876` | `null` |
| `811278-9873` | `null` |
| `20000229-2399` | `null` |
| `19000229-2399` | `SverigePersonnummerError.Date` |
| `19811218-9877` | `SverigePersonnummerError.Checksum` |
| `§11218-9876` | `SverigePersonnummerError.Characters` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SverigePersonnummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `SverigePersonnummerError.Length` | too few or too many characters once separators are removed | `811228-987` |
| `SverigePersonnummerError.Date` | the embedded date of birth is not a real calendar date | `198102909874` |
| `SverigePersonnummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SverigePersonnummer.Validate(string) : SverigePersonnummerError?` | Check a value; on failure, name the rule it broke. |
| `SverigePersonnummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SverigePersonnummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `SverigePersonnummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SverigePersonnummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SverigePersonnummer.Describe(SverigePersonnummerError) : string` | A fixed description of each error kind. |
| `SverigePersonnummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
