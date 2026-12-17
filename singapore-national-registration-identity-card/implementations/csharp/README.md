# PublicProjects.SingaporeNationalRegistrationIdentityCard

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SingaporeNationalRegistrationIdentityCard
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SingaporeNationalRegistrationIdentityCard.Validate("S1234567D"); // null
SingaporeNationalRegistrationIdentityCard.IsValid("S1234567D"); // true

// A malformed value fails with the rule it broke.
SingaporeNationalRegistrationIdentityCard.Validate("\u00a71234567D"); // SingaporeNationalRegistrationIdentityCardError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "S1234567D";
if (SingaporeNationalRegistrationIdentityCard.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SingaporeNationalRegistrationIdentityCard.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SingaporeNationalRegistrationIdentityCardError error) => error switch
{
        SingaporeNationalRegistrationIdentityCardError.Characters => "This number contains characters that are not allowed.",
        SingaporeNationalRegistrationIdentityCardError.Length => "This number has the wrong number of characters.",
        SingaporeNationalRegistrationIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
        SingaporeNationalRegistrationIdentityCardError.Date => "The date of birth in this number is not a real date.",
        SingaporeNationalRegistrationIdentityCardError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SingaporeNationalRegistrationIdentityCard.Validate("\u00a71234567D");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SingaporeNationalRegistrationIdentityCard id) => $"stored {id.Value.Length} characters";

var id = SingaporeNationalRegistrationIdentityCard.Parse("S1234567D");
Assert.Equal("S1234567D", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("S1234567D", SingaporeNationalRegistrationIdentityCard.Compact("S1234567D"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["S1234567D", "\u00a71234567D", ""];
var accepted = inputs.Where(SingaporeNationalRegistrationIdentityCard.IsValid).ToArray();
Assert.Equal(new[] { "S1234567D" }, accepted);

var problems = inputs.Select(SingaporeNationalRegistrationIdentityCard.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SingaporeNationalRegistrationIdentityCardException>(() => SingaporeNationalRegistrationIdentityCard.Parse("\u00a71234567D"));
Assert.Equal(SingaporeNationalRegistrationIdentityCardError.Characters, thrown.Error);
Assert.False(SingaporeNationalRegistrationIdentityCard.TryParse("\u00a71234567D", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `null` |
| `T1234567J` | `null` |
| `F1234567N` | `null` |
| `G1234567X` | `null` |
| `S1234567` | `SingaporeNationalRegistrationIdentityCardError.Length` |
| `01234567D` | `SingaporeNationalRegistrationIdentityCardError.Structure` |
| `F1234567D` | `SingaporeNationalRegistrationIdentityCardError.Checksum` |
| `§1234567D` | `SingaporeNationalRegistrationIdentityCardError.Characters` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SingaporeNationalRegistrationIdentityCardError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `SingaporeNationalRegistrationIdentityCardError.Length` | too few or too many characters once separators are removed | `S1234567` |
| `SingaporeNationalRegistrationIdentityCardError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `SingaporeNationalRegistrationIdentityCardError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SingaporeNationalRegistrationIdentityCard.Validate(string) : SingaporeNationalRegistrationIdentityCardError?` | Check a value; on failure, name the rule it broke. |
| `SingaporeNationalRegistrationIdentityCard.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SingaporeNationalRegistrationIdentityCard.Compact(string) : string` | The normalized form that is validated and stored. |
| `SingaporeNationalRegistrationIdentityCard` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SingaporeNationalRegistrationIdentityCardError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SingaporeNationalRegistrationIdentityCard.Describe(SingaporeNationalRegistrationIdentityCardError) : string` | A fixed description of each error kind. |
| `SingaporeNationalRegistrationIdentityCardException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
