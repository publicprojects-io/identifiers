# PublicProjects.ItaliaCodiceFiscale

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.ItaliaCodiceFiscale
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
ItaliaCodiceFiscale.Validate("RSSMRA85T10A562S"); // null
ItaliaCodiceFiscale.IsValid("RSSMRA85T10A562S"); // true

// A malformed value fails with the rule it broke.
ItaliaCodiceFiscale.Validate("\u00a7SSMRA85T10A562S"); // ItaliaCodiceFiscaleError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "RSSMRA85T10A562S";
if (ItaliaCodiceFiscale.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(ItaliaCodiceFiscale.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(ItaliaCodiceFiscaleError error) => error switch
{
        ItaliaCodiceFiscaleError.Characters => "This number contains characters that are not allowed.",
        ItaliaCodiceFiscaleError.Length => "This number has the wrong number of characters.",
        ItaliaCodiceFiscaleError.Checksum => "This number looks mistyped: its check digit does not match.",
        ItaliaCodiceFiscaleError.Date => "The date of birth in this number is not a real date.",
        ItaliaCodiceFiscaleError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = ItaliaCodiceFiscale.Validate("\u00a7SSMRA85T10A562S");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(ItaliaCodiceFiscale id) => $"stored {id.Value.Length} characters";

var id = ItaliaCodiceFiscale.Parse("RSSMRA85T10A562S");
Assert.Equal("RSSMRA85T10A562S", id.Value);
Assert.Equal("stored 16 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("RSSMRA85T10A562S", ItaliaCodiceFiscale.Compact("RSSMRA85T10A562S"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["RSSMRA85T10A562S", "\u00a7SSMRA85T10A562S", ""];
var accepted = inputs.Where(ItaliaCodiceFiscale.IsValid).ToArray();
Assert.Equal(new[] { "RSSMRA85T10A562S" }, accepted);

var problems = inputs.Select(ItaliaCodiceFiscale.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<ItaliaCodiceFiscaleException>(() => ItaliaCodiceFiscale.Parse("\u00a7SSMRA85T10A562S"));
Assert.Equal(ItaliaCodiceFiscaleError.Characters, thrown.Error);
Assert.False(ItaliaCodiceFiscale.TryParse("\u00a7SSMRA85T10A562S", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `null` |
| `RSSMRA85T10A562T` | `ItaliaCodiceFiscaleError.Checksum` |
| `RSSMRA85F10A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85T32A562S` | `ItaliaCodiceFiscaleError.Date` |
| `1SSMRA85T10A562S` | `ItaliaCodiceFiscaleError.Structure` |
| `RSSMRA85T10A562` | `ItaliaCodiceFiscaleError.Length` |
| `rssmra85t10a562s` | `ItaliaCodiceFiscaleError.Characters` |
| `RSSMRA62B25E205I` | `null` |
| `RSSMRA62B25E205Y` | `ItaliaCodiceFiscaleError.Checksum` |
| `RSSMRA85T50A562W` | `null` |
| `RSSMRA85T10A56NH` | `null` |
| `RSSMRA85G10A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85B70A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85T101562S` | `ItaliaCodiceFiscaleError.Structure` |
| `§SSMRA85T10A562S` | `ItaliaCodiceFiscaleError.Characters` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ItaliaCodiceFiscaleError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `ItaliaCodiceFiscaleError.Length` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `ItaliaCodiceFiscaleError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `ItaliaCodiceFiscaleError.Date` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `ItaliaCodiceFiscaleError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ItaliaCodiceFiscale.Validate(string) : ItaliaCodiceFiscaleError?` | Check a value; on failure, name the rule it broke. |
| `ItaliaCodiceFiscale.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `ItaliaCodiceFiscale.Compact(string) : string` | The normalized form that is validated and stored. |
| `ItaliaCodiceFiscale` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `ItaliaCodiceFiscaleError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `ItaliaCodiceFiscale.Describe(ItaliaCodiceFiscaleError) : string` | A fixed description of each error kind. |
| `ItaliaCodiceFiscaleException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
