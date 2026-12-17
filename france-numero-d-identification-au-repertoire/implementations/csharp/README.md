# PublicProjects.FranceNumeroDIdentificationAuRepertoire

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.FranceNumeroDIdentificationAuRepertoire
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
FranceNumeroDIdentificationAuRepertoire.Validate("2 55 08 14 168 025 38"); // null
FranceNumeroDIdentificationAuRepertoire.IsValid("2 55 08 14 168 025 38"); // true

// A malformed value fails with the rule it broke.
FranceNumeroDIdentificationAuRepertoire.Validate("\u00a7 55 08 14 168 025 38"); // FranceNumeroDIdentificationAuRepertoireError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "2 55 08 14 168 025 38";
if (FranceNumeroDIdentificationAuRepertoire.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(FranceNumeroDIdentificationAuRepertoire.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(FranceNumeroDIdentificationAuRepertoireError error) => error switch
{
        FranceNumeroDIdentificationAuRepertoireError.Characters => "This number contains characters that are not allowed.",
        FranceNumeroDIdentificationAuRepertoireError.Length => "This number has the wrong number of characters.",
        FranceNumeroDIdentificationAuRepertoireError.Checksum => "This number looks mistyped: its check digit does not match.",
        FranceNumeroDIdentificationAuRepertoireError.Date => "The date of birth in this number is not a real date.",
        FranceNumeroDIdentificationAuRepertoireError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = FranceNumeroDIdentificationAuRepertoire.Validate("\u00a7 55 08 14 168 025 38");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(FranceNumeroDIdentificationAuRepertoire id) => $"stored {id.Value.Length} characters";

var id = FranceNumeroDIdentificationAuRepertoire.Parse("2 55 08 14 168 025 38");
Assert.Equal("255081416802538", id.Value);
Assert.Equal("stored 15 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("255081416802538", FranceNumeroDIdentificationAuRepertoire.Compact("2 55 08 14 168 025 38"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["2 55 08 14 168 025 38", "\u00a7 55 08 14 168 025 38", ""];
var accepted = inputs.Where(FranceNumeroDIdentificationAuRepertoire.IsValid).ToArray();
Assert.Equal(new[] { "2 55 08 14 168 025 38" }, accepted);

var problems = inputs.Select(FranceNumeroDIdentificationAuRepertoire.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<FranceNumeroDIdentificationAuRepertoireException>(() => FranceNumeroDIdentificationAuRepertoire.Parse("\u00a7 55 08 14 168 025 38"));
Assert.Equal(FranceNumeroDIdentificationAuRepertoireError.Characters, thrown.Error);
Assert.False(FranceNumeroDIdentificationAuRepertoire.TryParse("\u00a7 55 08 14 168 025 38", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `null` |
| `185072C12345600` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |
| `1850775123456` | `FranceNumeroDIdentificationAuRepertoireError.Length` |
| `1850775123456x1` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |
| `A55081416802538` | `FranceNumeroDIdentificationAuRepertoireError.Structure` |
| `055081416802538` | `FranceNumeroDIdentificationAuRepertoireError.Checksum` |
| `§ 55 08 14 168 025 38` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `FranceNumeroDIdentificationAuRepertoireError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `FranceNumeroDIdentificationAuRepertoireError.Length` | too few or too many characters once separators are removed | `1850775123456` |
| `FranceNumeroDIdentificationAuRepertoireError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `FranceNumeroDIdentificationAuRepertoireError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `FranceNumeroDIdentificationAuRepertoire.Validate(string) : FranceNumeroDIdentificationAuRepertoireError?` | Check a value; on failure, name the rule it broke. |
| `FranceNumeroDIdentificationAuRepertoire.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `FranceNumeroDIdentificationAuRepertoire.Compact(string) : string` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `FranceNumeroDIdentificationAuRepertoireError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `FranceNumeroDIdentificationAuRepertoire.Describe(FranceNumeroDIdentificationAuRepertoireError) : string` | A fixed description of each error kind. |
| `FranceNumeroDIdentificationAuRepertoireException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
