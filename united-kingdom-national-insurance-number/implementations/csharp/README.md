# PublicProjects.UnitedKingdomNationalInsuranceNumber

Validate the **National Insurance Number (NINO)** of **United Kingdom** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.UnitedKingdomNationalInsuranceNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
UnitedKingdomNationalInsuranceNumber.Validate("AB 12 34 56 C"); // null
UnitedKingdomNationalInsuranceNumber.IsValid("AB 12 34 56 C"); // true

// A malformed value fails with the rule it broke.
UnitedKingdomNationalInsuranceNumber.Validate("\u00a7B 12 34 56 C"); // UnitedKingdomNationalInsuranceNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "AB 12 34 56 C";
if (UnitedKingdomNationalInsuranceNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(UnitedKingdomNationalInsuranceNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(UnitedKingdomNationalInsuranceNumberError error) => error switch
{
        UnitedKingdomNationalInsuranceNumberError.Characters => "This number contains characters that are not allowed.",
        UnitedKingdomNationalInsuranceNumberError.Length => "This number has the wrong number of characters.",
        UnitedKingdomNationalInsuranceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        UnitedKingdomNationalInsuranceNumberError.Date => "The date of birth in this number is not a real date.",
        UnitedKingdomNationalInsuranceNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = UnitedKingdomNationalInsuranceNumber.Validate("\u00a7B 12 34 56 C");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(UnitedKingdomNationalInsuranceNumber id) => $"stored {id.Value.Length} characters";

var id = UnitedKingdomNationalInsuranceNumber.Parse("AB 12 34 56 C");
Assert.Equal("AB123456C", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("AB123456C", UnitedKingdomNationalInsuranceNumber.Compact("AB 12 34 56 C"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["AB 12 34 56 C", "\u00a7B 12 34 56 C", ""];
var accepted = inputs.Where(UnitedKingdomNationalInsuranceNumber.IsValid).ToArray();
Assert.Equal(new[] { "AB 12 34 56 C" }, accepted);

var problems = inputs.Select(UnitedKingdomNationalInsuranceNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<UnitedKingdomNationalInsuranceNumberException>(() => UnitedKingdomNationalInsuranceNumber.Parse("\u00a7B 12 34 56 C"));
Assert.Equal(UnitedKingdomNationalInsuranceNumberError.Characters, thrown.Error);
Assert.False(UnitedKingdomNationalInsuranceNumber.TryParse("\u00a7B 12 34 56 C", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `null` |
| `JG103759A` | `null` |
| `DA123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AO123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `BG123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `ZZ123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AB123456E` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AB12345C` | `UnitedKingdomNationalInsuranceNumberError.Length` |
| `AB123456A` | `null` |
| `§B 12 34 56 C` | `UnitedKingdomNationalInsuranceNumberError.Characters` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UnitedKingdomNationalInsuranceNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `UnitedKingdomNationalInsuranceNumberError.Length` | too few or too many characters once separators are removed | `AB12345C` |
| `UnitedKingdomNationalInsuranceNumberError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedKingdomNationalInsuranceNumber.Validate(string) : UnitedKingdomNationalInsuranceNumberError?` | Check a value; on failure, name the rule it broke. |
| `UnitedKingdomNationalInsuranceNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `UnitedKingdomNationalInsuranceNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `UnitedKingdomNationalInsuranceNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `UnitedKingdomNationalInsuranceNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `UnitedKingdomNationalInsuranceNumber.Describe(UnitedKingdomNationalInsuranceNumberError) : string` | A fixed description of each error kind. |
| `UnitedKingdomNationalInsuranceNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
