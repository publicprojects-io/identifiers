# PublicProjects.UnitedKingdomNationalHealthServiceNumber

Validate the **National Health Service (NHS) Number** of **United Kingdom** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`united-kingdom-national-health-service-number`](https://github.com/publicprojects-io/united-kingdom-national-health-service-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

**Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.UnitedKingdomNationalHealthServiceNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
UnitedKingdomNationalHealthServiceNumber.Validate("943 476 5919"); // null
UnitedKingdomNationalHealthServiceNumber.IsValid("943 476 5919"); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalHealthServiceNumber.Validate("\u00a743 476 5919"); // UnitedKingdomNationalHealthServiceNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "943 476 5919";
if (UnitedKingdomNationalHealthServiceNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(UnitedKingdomNationalHealthServiceNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(UnitedKingdomNationalHealthServiceNumberError error) => error switch
{
        UnitedKingdomNationalHealthServiceNumberError.Characters => "This number contains characters that are not allowed.",
        UnitedKingdomNationalHealthServiceNumberError.Length => "This number has the wrong number of characters.",
        UnitedKingdomNationalHealthServiceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        UnitedKingdomNationalHealthServiceNumberError.Date => "The date of birth in this number is not a real date.",
        UnitedKingdomNationalHealthServiceNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = UnitedKingdomNationalHealthServiceNumber.Validate("\u00a743 476 5919");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(UnitedKingdomNationalHealthServiceNumber id) => $"stored {id.Value.Length} characters";

var id = UnitedKingdomNationalHealthServiceNumber.Parse("943 476 5919");
Assert.Equal("9434765919", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("9434765919", UnitedKingdomNationalHealthServiceNumber.Compact("943 476 5919"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["943 476 5919", "\u00a743 476 5919", ""];
var accepted = inputs.Where(UnitedKingdomNationalHealthServiceNumber.IsValid).ToArray();
Assert.Equal(new[] { "943 476 5919" }, accepted);

var problems = inputs.Select(UnitedKingdomNationalHealthServiceNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<UnitedKingdomNationalHealthServiceNumberException>(() => UnitedKingdomNationalHealthServiceNumber.Parse("\u00a743 476 5919"));
Assert.Equal(UnitedKingdomNationalHealthServiceNumberError.Characters, thrown.Error);
Assert.False(UnitedKingdomNationalHealthServiceNumber.TryParse("\u00a743 476 5919", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `943 476 5960` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `943 476 591` | `UnitedKingdomNationalHealthServiceNumberError.Length` |
| `943 476 59190` | `UnitedKingdomNationalHealthServiceNumberError.Length` |
| `943 476 591X` | `UnitedKingdomNationalHealthServiceNumberError.Characters` |
| (empty string) | `UnitedKingdomNationalHealthServiceNumberError.Characters` |
| `9434765080` | `null` |
| `9434765030` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `9434765918` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `§43 476 5919` | `UnitedKingdomNationalHealthServiceNumberError.Characters` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UnitedKingdomNationalHealthServiceNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `UnitedKingdomNationalHealthServiceNumberError.Length` | too few or too many characters once separators are removed | `943 476 591` |
| `UnitedKingdomNationalHealthServiceNumberError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalHealthServiceNumber.Validate(string) : UnitedKingdomNationalHealthServiceNumberError?` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalHealthServiceNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalHealthServiceNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalHealthServiceNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `UnitedKingdomNationalHealthServiceNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `UnitedKingdomNationalHealthServiceNumber.Describe(UnitedKingdomNationalHealthServiceNumberError) : string` | A fixed description of each error kind. |
| `UnitedKingdomNationalHealthServiceNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-health-service-number` for every input.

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

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
