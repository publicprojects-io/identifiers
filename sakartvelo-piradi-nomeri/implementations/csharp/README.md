# PublicProjects.SakartveloPiradiNomeri

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SakartveloPiradiNomeri
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SakartveloPiradiNomeri.Validate("01001012345"); // null
SakartveloPiradiNomeri.IsValid("01001012345"); // true

// A malformed value fails with the rule it broke.
SakartveloPiradiNomeri.Validate("\u00a71001012345"); // SakartveloPiradiNomeriError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "01001012345";
if (SakartveloPiradiNomeri.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SakartveloPiradiNomeri.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SakartveloPiradiNomeriError error) => error switch
{
        SakartveloPiradiNomeriError.Characters => "This number contains characters that are not allowed.",
        SakartveloPiradiNomeriError.Length => "This number has the wrong number of characters.",
        SakartveloPiradiNomeriError.Checksum => "This number looks mistyped: its check digit does not match.",
        SakartveloPiradiNomeriError.Date => "The date of birth in this number is not a real date.",
        SakartveloPiradiNomeriError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SakartveloPiradiNomeri.Validate("\u00a71001012345");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SakartveloPiradiNomeri id) => $"stored {id.Value.Length} characters";

var id = SakartveloPiradiNomeri.Parse("01001012345");
Assert.Equal("01001012345", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("01001012345", SakartveloPiradiNomeri.Compact("01001012345"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["01001012345", "\u00a71001012345", ""];
var accepted = inputs.Where(SakartveloPiradiNomeri.IsValid).ToArray();
Assert.Equal(new[] { "01001012345" }, accepted);

var problems = inputs.Select(SakartveloPiradiNomeri.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SakartveloPiradiNomeriException>(() => SakartveloPiradiNomeri.Parse("\u00a71001012345"));
Assert.Equal(SakartveloPiradiNomeriError.Characters, thrown.Error);
Assert.False(SakartveloPiradiNomeri.TryParse("\u00a71001012345", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01001012345` | `null` |
| `0100101234` | `SakartveloPiradiNomeriError.Length` |
| `§1001012345` | `SakartveloPiradiNomeriError.Characters` |

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Validation rules

Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SakartveloPiradiNomeriError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1001012345` |
| `SakartveloPiradiNomeriError.Length` | too few or too many characters once separators are removed | `0100101234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SakartveloPiradiNomeri.Validate(string) : SakartveloPiradiNomeriError?` | Check a value; on failure, name the rule it broke. |
| `SakartveloPiradiNomeri.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SakartveloPiradiNomeri.Compact(string) : string` | The normalized form that is validated and stored. |
| `SakartveloPiradiNomeri` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SakartveloPiradiNomeriError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SakartveloPiradiNomeri.Describe(SakartveloPiradiNomeriError) : string` | A fixed description of each error kind. |
| `SakartveloPiradiNomeriException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `sakartvelo-piradi-nomeri` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
