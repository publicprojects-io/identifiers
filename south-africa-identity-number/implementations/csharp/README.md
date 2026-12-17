# PublicProjects.SouthAfricaIdentityNumber

Validate the **South African Identity Number** of **South Africa** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SouthAfricaIdentityNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SouthAfricaIdentityNumber.Validate("8001015009087"); // null
SouthAfricaIdentityNumber.IsValid("8001015009087"); // true

// A malformed value fails with the rule it broke.
SouthAfricaIdentityNumber.Validate("\u00a7001015009087"); // SouthAfricaIdentityNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "8001015009087";
if (SouthAfricaIdentityNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SouthAfricaIdentityNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SouthAfricaIdentityNumberError error) => error switch
{
        SouthAfricaIdentityNumberError.Characters => "This number contains characters that are not allowed.",
        SouthAfricaIdentityNumberError.Length => "This number has the wrong number of characters.",
        SouthAfricaIdentityNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        SouthAfricaIdentityNumberError.Date => "The date of birth in this number is not a real date.",
        SouthAfricaIdentityNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SouthAfricaIdentityNumber.Validate("\u00a7001015009087");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SouthAfricaIdentityNumber id) => $"stored {id.Value.Length} characters";

var id = SouthAfricaIdentityNumber.Parse("8001015009087");
Assert.Equal("8001015009087", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("8001015009087", SouthAfricaIdentityNumber.Compact("8001015009087"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["8001015009087", "\u00a7001015009087", ""];
var accepted = inputs.Where(SouthAfricaIdentityNumber.IsValid).ToArray();
Assert.Equal(new[] { "8001015009087" }, accepted);

var problems = inputs.Select(SouthAfricaIdentityNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SouthAfricaIdentityNumberException>(() => SouthAfricaIdentityNumber.Parse("\u00a7001015009087"));
Assert.Equal(SouthAfricaIdentityNumberError.Characters, thrown.Error);
Assert.False(SouthAfricaIdentityNumber.TryParse("\u00a7001015009087", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `null` |
| `8001015009086` | `SouthAfricaIdentityNumberError.Checksum` |
| `8013015009087` | `SouthAfricaIdentityNumberError.Date` |
| `800101500908` | `SouthAfricaIdentityNumberError.Length` |
| `800101500908x` | `SouthAfricaIdentityNumberError.Characters` |
| `8001015009287` | `SouthAfricaIdentityNumberError.Structure` |
| `§001015009087` | `SouthAfricaIdentityNumberError.Characters` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SouthAfricaIdentityNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `SouthAfricaIdentityNumberError.Length` | too few or too many characters once separators are removed | `800101500908` |
| `SouthAfricaIdentityNumberError.Date` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `SouthAfricaIdentityNumberError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `SouthAfricaIdentityNumberError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SouthAfricaIdentityNumber.Validate(string) : SouthAfricaIdentityNumberError?` | Check a value; on failure, name the rule it broke. |
| `SouthAfricaIdentityNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SouthAfricaIdentityNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `SouthAfricaIdentityNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SouthAfricaIdentityNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SouthAfricaIdentityNumber.Describe(SouthAfricaIdentityNumberError) : string` | A fixed description of each error kind. |
| `SouthAfricaIdentityNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
