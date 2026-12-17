# PublicProjects.MaltaPassportNumber

Validate the **National Passport Number** of **Malta** — Numru tal-Passaport (Malta) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`malta-passport-number`](https://github.com/publicprojects-io/malta-passport-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Seven numerical digits, issued by Identity Malta (formerly the Civil Registration Directorate).

**Where to find it:** Maltese passport (Passaport) issued by Identity Malta.

| | |
|---|---|
| Country | Malta, ISO 3166 code `MT` |
| Identifier | National Passport Number |
| Native name | Numru tal-Passaport |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.MaltaPassportNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
MaltaPassportNumber.Validate("1234567"); // null
MaltaPassportNumber.IsValid("1234567"); // true

// A malformed value fails with the rule it broke.
MaltaPassportNumber.Validate("\u00a7234567"); // MaltaPassportNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1234567";
if (MaltaPassportNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(MaltaPassportNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(MaltaPassportNumberError error) => error switch
{
        MaltaPassportNumberError.Characters => "This number contains characters that are not allowed.",
        MaltaPassportNumberError.Length => "This number has the wrong number of characters.",
        MaltaPassportNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        MaltaPassportNumberError.Date => "The date of birth in this number is not a real date.",
        MaltaPassportNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = MaltaPassportNumber.Validate("\u00a7234567");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(MaltaPassportNumber id) => $"stored {id.Value.Length} characters";

var id = MaltaPassportNumber.Parse("1234567");
Assert.Equal("1234567", id.Value);
Assert.Equal("stored 7 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1234567", MaltaPassportNumber.Compact("1234567"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1234567", "\u00a7234567", ""];
var accepted = inputs.Where(MaltaPassportNumber.IsValid).ToArray();
Assert.Equal(new[] { "1234567" }, accepted);

var problems = inputs.Select(MaltaPassportNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<MaltaPassportNumberException>(() => MaltaPassportNumber.Parse("\u00a7234567"));
Assert.Equal(MaltaPassportNumberError.Characters, thrown.Error);
Assert.False(MaltaPassportNumber.TryParse("\u00a7234567", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567` | `null` |
| `123456` | `MaltaPassportNumberError.Length` |
| `§234567` | `MaltaPassportNumberError.Characters` |

## Format

7 numerical digits issued by the Civil Registration Directorate.

## Validation rules

Seven digits, issued by the Civil Registration Directorate. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MaltaPassportNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567` |
| `MaltaPassportNumberError.Length` | too few or too many characters once separators are removed | `123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MaltaPassportNumber.Validate(string) : MaltaPassportNumberError?` | Check a value; on failure, name the rule it broke. |
| `MaltaPassportNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `MaltaPassportNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `MaltaPassportNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `MaltaPassportNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `MaltaPassportNumber.Describe(MaltaPassportNumberError) : string` | A fixed description of each error kind. |
| `MaltaPassportNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `malta-passport-number` for every input.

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

- [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)
- [Specification](spec/index.md)
- Lily Design System `malta-passport-number-input` and `malta-passport-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
