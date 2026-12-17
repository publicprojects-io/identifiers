# PublicProjects.UkrayinaRnokpp

Validate the **Taxpayer Registration Card Number (RNOKPP)** of **Ukraine** — Реєстраційний номер облікової картки платника податків (РНОКПП) (Україна (Ukrayina)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`ukrayina-rnokpp`](https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

**Where to find it:** Printed on the Taxpayer Registration Card (Картка платника податків) and required for employment, banking, and Ukraine's mandatory state social (including health) insurance records.

| | |
|---|---|
| Country | Ukraine (Україна (Ukrayina)), ISO 3166 code `UA` |
| Identifier | Taxpayer Registration Card Number (RNOKPP) |
| Native name | Реєстраційний номер облікової картки платника податків (РНОКПП) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.UkrayinaRnokpp
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
UkrayinaRnokpp.Validate("3006321856"); // null
UkrayinaRnokpp.IsValid("3006321856"); // true

// A malformed value fails with the rule it broke.
UkrayinaRnokpp.Validate("\u00a7006321856"); // UkrayinaRnokppError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "3006321856";
if (UkrayinaRnokpp.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(UkrayinaRnokpp.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(UkrayinaRnokppError error) => error switch
{
        UkrayinaRnokppError.Characters => "This number contains characters that are not allowed.",
        UkrayinaRnokppError.Length => "This number has the wrong number of characters.",
        UkrayinaRnokppError.Checksum => "This number looks mistyped: its check digit does not match.",
        UkrayinaRnokppError.Date => "The date of birth in this number is not a real date.",
        UkrayinaRnokppError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = UkrayinaRnokpp.Validate("\u00a7006321856");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(UkrayinaRnokpp id) => $"stored {id.Value.Length} characters";

var id = UkrayinaRnokpp.Parse("3006321856");
Assert.Equal("3006321856", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("3006321856", UkrayinaRnokpp.Compact("3006321856"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["3006321856", "\u00a7006321856", ""];
var accepted = inputs.Where(UkrayinaRnokpp.IsValid).ToArray();
Assert.Equal(new[] { "3006321856" }, accepted);

var problems = inputs.Select(UkrayinaRnokpp.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<UkrayinaRnokppException>(() => UkrayinaRnokpp.Parse("\u00a7006321856"));
Assert.Equal(UkrayinaRnokppError.Characters, thrown.Error);
Assert.False(UkrayinaRnokpp.TryParse("\u00a7006321856", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3006321856` | `null` |
| `300632185` | `UkrayinaRnokppError.Length` |
| `0006321856` | `UkrayinaRnokppError.Checksum` |
| `§006321856` | `UkrayinaRnokppError.Characters` |

## Format

Ten digits. The first five encode date of birth as the number of days elapsed since 1 January 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm over the first nine digits.

## Validation rules

Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UkrayinaRnokppError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§006321856` |
| `UkrayinaRnokppError.Length` | too few or too many characters once separators are removed | `300632185` |
| `UkrayinaRnokppError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0006321856` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UkrayinaRnokpp.Validate(string) : UkrayinaRnokppError?` | Check a value; on failure, name the rule it broke. |
| `UkrayinaRnokpp.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `UkrayinaRnokpp.Compact(string) : string` | The normalized form that is validated and stored. |
| `UkrayinaRnokpp` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `UkrayinaRnokppError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `UkrayinaRnokpp.Describe(UkrayinaRnokppError) : string` | A fixed description of each error kind. |
| `UkrayinaRnokppException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `ukrayina-rnokpp` for every input.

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

- [Taxpayer Identification Number#Ukraine](https://en.wikipedia.org/wiki/Taxpayer_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-input` and `ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
