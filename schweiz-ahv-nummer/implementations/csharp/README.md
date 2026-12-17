# PublicProjects.SchweizAhvNummer

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SchweizAhvNummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SchweizAhvNummer.Validate("756.9217.0769.85"); // null
SchweizAhvNummer.IsValid("756.9217.0769.85"); // true

// A malformed value fails with the rule it broke.
SchweizAhvNummer.Validate("\u00a756.9217.0769.85"); // SchweizAhvNummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "756.9217.0769.85";
if (SchweizAhvNummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SchweizAhvNummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SchweizAhvNummerError error) => error switch
{
        SchweizAhvNummerError.Characters => "This number contains characters that are not allowed.",
        SchweizAhvNummerError.Length => "This number has the wrong number of characters.",
        SchweizAhvNummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        SchweizAhvNummerError.Date => "The date of birth in this number is not a real date.",
        SchweizAhvNummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SchweizAhvNummer.Validate("\u00a756.9217.0769.85");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SchweizAhvNummer id) => $"stored {id.Value.Length} characters";

var id = SchweizAhvNummer.Parse("756.9217.0769.85");
Assert.Equal("7569217076985", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("7569217076985", SchweizAhvNummer.Compact("756.9217.0769.85"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["756.9217.0769.85", "\u00a756.9217.0769.85", ""];
var accepted = inputs.Where(SchweizAhvNummer.IsValid).ToArray();
Assert.Equal(new[] { "756.9217.0769.85" }, accepted);

var problems = inputs.Select(SchweizAhvNummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SchweizAhvNummerException>(() => SchweizAhvNummer.Parse("\u00a756.9217.0769.85"));
Assert.Equal(SchweizAhvNummerError.Characters, thrown.Error);
Assert.False(SchweizAhvNummer.TryParse("\u00a756.9217.0769.85", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `null` |
| `756.9217.0769.84` | `SchweizAhvNummerError.Checksum` |
| `757.9217.0769.85` | `SchweizAhvNummerError.Structure` |
| `756.9217.0769.8` | `SchweizAhvNummerError.Length` |
| `756.9217.0769.8x` | `SchweizAhvNummerError.Characters` |
| `756.9217.0706.00` | `null` |
| `755.9217.0769.85` | `SchweizAhvNummerError.Structure` |
| `§56.9217.0769.85` | `SchweizAhvNummerError.Characters` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SchweizAhvNummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `SchweizAhvNummerError.Length` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `SchweizAhvNummerError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `SchweizAhvNummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SchweizAhvNummer.Validate(string) : SchweizAhvNummerError?` | Check a value; on failure, name the rule it broke. |
| `SchweizAhvNummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SchweizAhvNummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `SchweizAhvNummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SchweizAhvNummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SchweizAhvNummer.Describe(SchweizAhvNummerError) : string` | A fixed description of each error kind. |
| `SchweizAhvNummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
