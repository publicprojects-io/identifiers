# PublicProjects.AustraliaIndividualHealthcareIdentifier

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`australia-individual-healthcare-identifier`](https://github.com/publicprojects-io/australia-individual-healthcare-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.AustraliaIndividualHealthcareIdentifier
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
AustraliaIndividualHealthcareIdentifier.Validate("8003 6087 6543 2109"); // null
AustraliaIndividualHealthcareIdentifier.IsValid("8003 6087 6543 2109"); // true

// A malformed value fails with the rule it broke.
AustraliaIndividualHealthcareIdentifier.Validate("\u00a7003 6087 6543 2109"); // AustraliaIndividualHealthcareIdentifierError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "8003 6087 6543 2109";
if (AustraliaIndividualHealthcareIdentifier.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(AustraliaIndividualHealthcareIdentifier.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(AustraliaIndividualHealthcareIdentifierError error) => error switch
{
        AustraliaIndividualHealthcareIdentifierError.Characters => "This number contains characters that are not allowed.",
        AustraliaIndividualHealthcareIdentifierError.Length => "This number has the wrong number of characters.",
        AustraliaIndividualHealthcareIdentifierError.Checksum => "This number looks mistyped: its check digit does not match.",
        AustraliaIndividualHealthcareIdentifierError.Date => "The date of birth in this number is not a real date.",
        AustraliaIndividualHealthcareIdentifierError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = AustraliaIndividualHealthcareIdentifier.Validate("\u00a7003 6087 6543 2109");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(AustraliaIndividualHealthcareIdentifier id) => $"stored {id.Value.Length} characters";

var id = AustraliaIndividualHealthcareIdentifier.Parse("8003 6087 6543 2109");
Assert.Equal("8003608765432109", id.Value);
Assert.Equal("stored 16 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("8003608765432109", AustraliaIndividualHealthcareIdentifier.Compact("8003 6087 6543 2109"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["8003 6087 6543 2109", "\u00a7003 6087 6543 2109", ""];
var accepted = inputs.Where(AustraliaIndividualHealthcareIdentifier.IsValid).ToArray();
Assert.Equal(new[] { "8003 6087 6543 2109" }, accepted);

var problems = inputs.Select(AustraliaIndividualHealthcareIdentifier.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<AustraliaIndividualHealthcareIdentifierException>(() => AustraliaIndividualHealthcareIdentifier.Parse("\u00a7003 6087 6543 2109"));
Assert.Equal(AustraliaIndividualHealthcareIdentifierError.Characters, thrown.Error);
Assert.False(AustraliaIndividualHealthcareIdentifier.TryParse("\u00a7003 6087 6543 2109", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `null` |
| `800360876543210` | `AustraliaIndividualHealthcareIdentifierError.Length` |
| `0003608765432109` | `AustraliaIndividualHealthcareIdentifierError.Structure` |
| `8003600765432109` | `AustraliaIndividualHealthcareIdentifierError.Checksum` |
| `§003 6087 6543 2109` | `AustraliaIndividualHealthcareIdentifierError.Characters` |

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Validation rules

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AustraliaIndividualHealthcareIdentifierError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§003 6087 6543 2109` |
| `AustraliaIndividualHealthcareIdentifierError.Length` | too few or too many characters once separators are removed | `800360876543210` |
| `AustraliaIndividualHealthcareIdentifierError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0003608765432109` |
| `AustraliaIndividualHealthcareIdentifierError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8003600765432109` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AustraliaIndividualHealthcareIdentifier.Validate(string) : AustraliaIndividualHealthcareIdentifierError?` | Check a value; on failure, name the rule it broke. |
| `AustraliaIndividualHealthcareIdentifier.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `AustraliaIndividualHealthcareIdentifier.Compact(string) : string` | The normalized form that is validated and stored. |
| `AustraliaIndividualHealthcareIdentifier` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `AustraliaIndividualHealthcareIdentifierError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `AustraliaIndividualHealthcareIdentifier.Describe(AustraliaIndividualHealthcareIdentifierError) : string` | A fixed description of each error kind. |
| `AustraliaIndividualHealthcareIdentifierException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `australia-individual-healthcare-identifier` for every input.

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

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- [Specification](spec/index.md)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
