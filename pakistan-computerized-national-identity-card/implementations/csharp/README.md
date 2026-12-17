# PublicProjects.PakistanComputerizedNationalIdentityCard

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.PakistanComputerizedNationalIdentityCard
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
PakistanComputerizedNationalIdentityCard.Validate("35202-1234567-1"); // null
PakistanComputerizedNationalIdentityCard.IsValid("35202-1234567-1"); // true

// A malformed value fails with the rule it broke.
PakistanComputerizedNationalIdentityCard.Validate("\u00a75202-1234567-1"); // PakistanComputerizedNationalIdentityCardError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "35202-1234567-1";
if (PakistanComputerizedNationalIdentityCard.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(PakistanComputerizedNationalIdentityCard.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(PakistanComputerizedNationalIdentityCardError error) => error switch
{
        PakistanComputerizedNationalIdentityCardError.Characters => "This number contains characters that are not allowed.",
        PakistanComputerizedNationalIdentityCardError.Length => "This number has the wrong number of characters.",
        PakistanComputerizedNationalIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
        PakistanComputerizedNationalIdentityCardError.Date => "The date of birth in this number is not a real date.",
        PakistanComputerizedNationalIdentityCardError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = PakistanComputerizedNationalIdentityCard.Validate("\u00a75202-1234567-1");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(PakistanComputerizedNationalIdentityCard id) => $"stored {id.Value.Length} characters";

var id = PakistanComputerizedNationalIdentityCard.Parse("35202-1234567-1");
Assert.Equal("3520212345671", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("3520212345671", PakistanComputerizedNationalIdentityCard.Compact("35202-1234567-1"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["35202-1234567-1", "\u00a75202-1234567-1", ""];
var accepted = inputs.Where(PakistanComputerizedNationalIdentityCard.IsValid).ToArray();
Assert.Equal(new[] { "35202-1234567-1" }, accepted);

var problems = inputs.Select(PakistanComputerizedNationalIdentityCard.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<PakistanComputerizedNationalIdentityCardException>(() => PakistanComputerizedNationalIdentityCard.Parse("\u00a75202-1234567-1"));
Assert.Equal(PakistanComputerizedNationalIdentityCardError.Characters, thrown.Error);
Assert.False(PakistanComputerizedNationalIdentityCard.TryParse("\u00a75202-1234567-1", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `35202-1234567-1` | `null` |
| `352021234567` | `PakistanComputerizedNationalIdentityCardError.Length` |
| `0520212345671` | `PakistanComputerizedNationalIdentityCardError.Structure` |
| `§5202-1234567-1` | `PakistanComputerizedNationalIdentityCardError.Characters` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PakistanComputerizedNationalIdentityCardError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `PakistanComputerizedNationalIdentityCardError.Length` | too few or too many characters once separators are removed | `352021234567` |
| `PakistanComputerizedNationalIdentityCardError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PakistanComputerizedNationalIdentityCard.Validate(string) : PakistanComputerizedNationalIdentityCardError?` | Check a value; on failure, name the rule it broke. |
| `PakistanComputerizedNationalIdentityCard.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `PakistanComputerizedNationalIdentityCard.Compact(string) : string` | The normalized form that is validated and stored. |
| `PakistanComputerizedNationalIdentityCard` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `PakistanComputerizedNationalIdentityCardError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `PakistanComputerizedNationalIdentityCard.Describe(PakistanComputerizedNationalIdentityCardError) : string` | A fixed description of each error kind. |
| `PakistanComputerizedNationalIdentityCardException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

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

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
