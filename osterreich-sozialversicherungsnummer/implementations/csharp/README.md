# PublicProjects.OsterreichSozialversicherungsnummer

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.OsterreichSozialversicherungsnummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
OsterreichSozialversicherungsnummer.Validate("1237 010180"); // null
OsterreichSozialversicherungsnummer.IsValid("1237 010180"); // true

// A malformed value fails with the rule it broke.
OsterreichSozialversicherungsnummer.Validate("\u00a7237 010180"); // OsterreichSozialversicherungsnummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1237 010180";
if (OsterreichSozialversicherungsnummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(OsterreichSozialversicherungsnummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(OsterreichSozialversicherungsnummerError error) => error switch
{
        OsterreichSozialversicherungsnummerError.Characters => "This number contains characters that are not allowed.",
        OsterreichSozialversicherungsnummerError.Length => "This number has the wrong number of characters.",
        OsterreichSozialversicherungsnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        OsterreichSozialversicherungsnummerError.Date => "The date of birth in this number is not a real date.",
        OsterreichSozialversicherungsnummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = OsterreichSozialversicherungsnummer.Validate("\u00a7237 010180");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(OsterreichSozialversicherungsnummer id) => $"stored {id.Value.Length} characters";

var id = OsterreichSozialversicherungsnummer.Parse("1237 010180");
Assert.Equal("1237010180", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1237010180", OsterreichSozialversicherungsnummer.Compact("1237 010180"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1237 010180", "\u00a7237 010180", ""];
var accepted = inputs.Where(OsterreichSozialversicherungsnummer.IsValid).ToArray();
Assert.Equal(new[] { "1237 010180" }, accepted);

var problems = inputs.Select(OsterreichSozialversicherungsnummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<OsterreichSozialversicherungsnummerException>(() => OsterreichSozialversicherungsnummer.Parse("\u00a7237 010180"));
Assert.Equal(OsterreichSozialversicherungsnummerError.Characters, thrown.Error);
Assert.False(OsterreichSozialversicherungsnummer.TryParse("\u00a7237 010180", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `null` |
| `1238 010180` | `OsterreichSozialversicherungsnummerError.Checksum` |
| `1237 320180` | `OsterreichSozialversicherungsnummerError.Date` |
| `1237 01018` | `OsterreichSozialversicherungsnummerError.Length` |
| `0237010180` | `OsterreichSozialversicherungsnummerError.Structure` |
| `§237 010180` | `OsterreichSozialversicherungsnummerError.Characters` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `OsterreichSozialversicherungsnummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `OsterreichSozialversicherungsnummerError.Length` | too few or too many characters once separators are removed | `1237 01018` |
| `OsterreichSozialversicherungsnummerError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `OsterreichSozialversicherungsnummerError.Date` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `OsterreichSozialversicherungsnummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `OsterreichSozialversicherungsnummer.Validate(string) : OsterreichSozialversicherungsnummerError?` | Check a value; on failure, name the rule it broke. |
| `OsterreichSozialversicherungsnummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `OsterreichSozialversicherungsnummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `OsterreichSozialversicherungsnummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `OsterreichSozialversicherungsnummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `OsterreichSozialversicherungsnummer.Describe(OsterreichSozialversicherungsnummerError) : string` | A fixed description of each error kind. |
| `OsterreichSozialversicherungsnummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
