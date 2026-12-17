# PublicProjects.BharatAadhaar

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`bharat-aadhaar`](https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.BharatAadhaar
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
BharatAadhaar.Validate("2341 2341 2346"); // null
BharatAadhaar.IsValid("2341 2341 2346"); // true

// A malformed value fails with the rule it broke.
BharatAadhaar.Validate("\u00a7341 2341 2346"); // BharatAadhaarError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "2341 2341 2346";
if (BharatAadhaar.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(BharatAadhaar.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(BharatAadhaarError error) => error switch
{
        BharatAadhaarError.Characters => "This number contains characters that are not allowed.",
        BharatAadhaarError.Length => "This number has the wrong number of characters.",
        BharatAadhaarError.Checksum => "This number looks mistyped: its check digit does not match.",
        BharatAadhaarError.Date => "The date of birth in this number is not a real date.",
        BharatAadhaarError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = BharatAadhaar.Validate("\u00a7341 2341 2346");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(BharatAadhaar id) => $"stored {id.Value.Length} characters";

var id = BharatAadhaar.Parse("2341 2341 2346");
Assert.Equal("234123412346", id.Value);
Assert.Equal("stored 12 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("234123412346", BharatAadhaar.Compact("2341 2341 2346"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["2341 2341 2346", "\u00a7341 2341 2346", ""];
var accepted = inputs.Where(BharatAadhaar.IsValid).ToArray();
Assert.Equal(new[] { "2341 2341 2346" }, accepted);

var problems = inputs.Select(BharatAadhaar.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<BharatAadhaarException>(() => BharatAadhaar.Parse("\u00a7341 2341 2346"));
Assert.Equal(BharatAadhaarError.Characters, thrown.Error);
Assert.False(BharatAadhaar.TryParse("\u00a7341 2341 2346", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2341 2341 2346` | `null` |
| `2345678901` | `BharatAadhaarError.Length` |
| `23456789012x` | `BharatAadhaarError.Characters` |
| `1341 2341 2346` | `BharatAadhaarError.Structure` |
| `2341 2341 2345` | `BharatAadhaarError.Checksum` |
| `§341 2341 2346` | `BharatAadhaarError.Characters` |

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Validation rules

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BharatAadhaarError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `23456789012x` |
| `BharatAadhaarError.Length` | too few or too many characters once separators are removed | `2345678901` |
| `BharatAadhaarError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1341 2341 2346` |
| `BharatAadhaarError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `2341 2341 2345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAadhaar.Validate(string) : BharatAadhaarError?` | Check a value; on failure, name the rule it broke. |
| `BharatAadhaar.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `BharatAadhaar.Compact(string) : string` | The normalized form that is validated and stored. |
| `BharatAadhaar` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `BharatAadhaarError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `BharatAadhaar.Describe(BharatAadhaarError) : string` | A fixed description of each error kind. |
| `BharatAadhaarException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `bharat-aadhaar` for every input.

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

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- [Specification](spec/index.md)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
