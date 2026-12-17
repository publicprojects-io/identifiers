# PublicProjects.SlovenskoPas

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SlovenskoPas
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SlovenskoPas.Validate("AB1234567"); // null
SlovenskoPas.IsValid("AB1234567"); // true

// A malformed value fails with the rule it broke.
SlovenskoPas.Validate("\u00a7B1234567"); // SlovenskoPasError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "AB1234567";
if (SlovenskoPas.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SlovenskoPas.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SlovenskoPasError error) => error switch
{
        SlovenskoPasError.Characters => "This number contains characters that are not allowed.",
        SlovenskoPasError.Length => "This number has the wrong number of characters.",
        SlovenskoPasError.Checksum => "This number looks mistyped: its check digit does not match.",
        SlovenskoPasError.Date => "The date of birth in this number is not a real date.",
        SlovenskoPasError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SlovenskoPas.Validate("\u00a7B1234567");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SlovenskoPas id) => $"stored {id.Value.Length} characters";

var id = SlovenskoPas.Parse("AB1234567");
Assert.Equal("AB1234567", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("AB1234567", SlovenskoPas.Compact("AB1234567"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["AB1234567", "\u00a7B1234567", ""];
var accepted = inputs.Where(SlovenskoPas.IsValid).ToArray();
Assert.Equal(new[] { "AB1234567" }, accepted);

var problems = inputs.Select(SlovenskoPas.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SlovenskoPasException>(() => SlovenskoPas.Parse("\u00a7B1234567"));
Assert.Equal(SlovenskoPasError.Characters, thrown.Error);
Assert.False(SlovenskoPas.TryParse("\u00a7B1234567", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB1234567` | `null` |
| `AB123456` | `SlovenskoPasError.Length` |
| `0B1234567` | `SlovenskoPasError.Structure` |
| `§B1234567` | `SlovenskoPasError.Characters` |

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Validation rules

Two upper-case letters followed by seven digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SlovenskoPasError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B1234567` |
| `SlovenskoPasError.Length` | too few or too many characters once separators are removed | `AB123456` |
| `SlovenskoPasError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenskoPas.Validate(string) : SlovenskoPasError?` | Check a value; on failure, name the rule it broke. |
| `SlovenskoPas.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SlovenskoPas.Compact(string) : string` | The normalized form that is validated and stored. |
| `SlovenskoPas` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SlovenskoPasError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SlovenskoPas.Describe(SlovenskoPasError) : string` | A fixed description of each error kind. |
| `SlovenskoPasException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `slovensko-pas` for every input.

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

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- [Specification](spec/index.md)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
