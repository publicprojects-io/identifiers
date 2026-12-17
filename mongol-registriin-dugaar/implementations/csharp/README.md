# PublicProjects.MongolRegistriinDugaar

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.MongolRegistriinDugaar
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
MongolRegistriinDugaar.Validate("\u0423\u041190010112"); // null
MongolRegistriinDugaar.IsValid("\u0423\u041190010112"); // true

// A malformed value fails with the rule it broke.
MongolRegistriinDugaar.Validate("\u00a7\u041190010112"); // MongolRegistriinDugaarError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "\u0423\u041190010112";
if (MongolRegistriinDugaar.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(MongolRegistriinDugaar.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(MongolRegistriinDugaarError error) => error switch
{
        MongolRegistriinDugaarError.Characters => "This number contains characters that are not allowed.",
        MongolRegistriinDugaarError.Length => "This number has the wrong number of characters.",
        MongolRegistriinDugaarError.Checksum => "This number looks mistyped: its check digit does not match.",
        MongolRegistriinDugaarError.Date => "The date of birth in this number is not a real date.",
        MongolRegistriinDugaarError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = MongolRegistriinDugaar.Validate("\u00a7\u041190010112");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(MongolRegistriinDugaar id) => $"stored {id.Value.Length} characters";

var id = MongolRegistriinDugaar.Parse("\u0423\u041190010112");
Assert.Equal("\u0423\u041190010112", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("\u0423\u041190010112", MongolRegistriinDugaar.Compact("\u0423\u041190010112"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["\u0423\u041190010112", "\u00a7\u041190010112", ""];
var accepted = inputs.Where(MongolRegistriinDugaar.IsValid).ToArray();
Assert.Equal(new[] { "\u0423\u041190010112" }, accepted);

var problems = inputs.Select(MongolRegistriinDugaar.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<MongolRegistriinDugaarException>(() => MongolRegistriinDugaar.Parse("\u00a7\u041190010112"));
Assert.Equal(MongolRegistriinDugaarError.Characters, thrown.Error);
Assert.False(MongolRegistriinDugaar.TryParse("\u00a7\u041190010112", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `УБ90010112` | `null` |
| `УБ9001011` | `MongolRegistriinDugaarError.Length` |
| `У190010112` | `MongolRegistriinDugaarError.Structure` |
| `УБ90130112` | `MongolRegistriinDugaarError.Date` |
| `ӨҮ02270934` | `null` |
| `уб90010112` | `MongolRegistriinDugaarError.Characters` |
| `UB90010112` | `MongolRegistriinDugaarError.Characters` |
| `§Б90010112` | `MongolRegistriinDugaarError.Characters` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MongolRegistriinDugaarError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `MongolRegistriinDugaarError.Length` | too few or too many characters once separators are removed | `УБ9001011` |
| `MongolRegistriinDugaarError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `MongolRegistriinDugaarError.Date` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MongolRegistriinDugaar.Validate(string) : MongolRegistriinDugaarError?` | Check a value; on failure, name the rule it broke. |
| `MongolRegistriinDugaar.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `MongolRegistriinDugaar.Compact(string) : string` | The normalized form that is validated and stored. |
| `MongolRegistriinDugaar` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `MongolRegistriinDugaarError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `MongolRegistriinDugaar.Describe(MongolRegistriinDugaarError) : string` | A fixed description of each error kind. |
| `MongolRegistriinDugaarException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
