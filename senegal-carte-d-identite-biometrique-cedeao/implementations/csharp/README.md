# PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SenegalCarteDIdentiteBiometriqueCedeao.Validate("1 01 19800115 12345 6"); // null
SenegalCarteDIdentiteBiometriqueCedeao.IsValid("1 01 19800115 12345 6"); // true

// A malformed value fails with the rule it broke.
SenegalCarteDIdentiteBiometriqueCedeao.Validate("\u00a7 01 19800115 12345 6"); // SenegalCarteDIdentiteBiometriqueCedeaoError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1 01 19800115 12345 6";
if (SenegalCarteDIdentiteBiometriqueCedeao.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SenegalCarteDIdentiteBiometriqueCedeao.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SenegalCarteDIdentiteBiometriqueCedeaoError error) => error switch
{
        SenegalCarteDIdentiteBiometriqueCedeaoError.Characters => "This number contains characters that are not allowed.",
        SenegalCarteDIdentiteBiometriqueCedeaoError.Length => "This number has the wrong number of characters.",
        SenegalCarteDIdentiteBiometriqueCedeaoError.Checksum => "This number looks mistyped: its check digit does not match.",
        SenegalCarteDIdentiteBiometriqueCedeaoError.Date => "The date of birth in this number is not a real date.",
        SenegalCarteDIdentiteBiometriqueCedeaoError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SenegalCarteDIdentiteBiometriqueCedeao.Validate("\u00a7 01 19800115 12345 6");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SenegalCarteDIdentiteBiometriqueCedeao id) => $"stored {id.Value.Length} characters";

var id = SenegalCarteDIdentiteBiometriqueCedeao.Parse("1 01 19800115 12345 6");
Assert.Equal("10119800115123456", id.Value);
Assert.Equal("stored 17 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("10119800115123456", SenegalCarteDIdentiteBiometriqueCedeao.Compact("1 01 19800115 12345 6"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1 01 19800115 12345 6", "\u00a7 01 19800115 12345 6", ""];
var accepted = inputs.Where(SenegalCarteDIdentiteBiometriqueCedeao.IsValid).ToArray();
Assert.Equal(new[] { "1 01 19800115 12345 6" }, accepted);

var problems = inputs.Select(SenegalCarteDIdentiteBiometriqueCedeao.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SenegalCarteDIdentiteBiometriqueCedeaoException>(() => SenegalCarteDIdentiteBiometriqueCedeao.Parse("\u00a7 01 19800115 12345 6"));
Assert.Equal(SenegalCarteDIdentiteBiometriqueCedeaoError.Characters, thrown.Error);
Assert.False(SenegalCarteDIdentiteBiometriqueCedeao.TryParse("\u00a7 01 19800115 12345 6", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `null` |
| `1011980011512345` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Length` |
| `30119800115123456` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Structure` |
| `10119800230123456` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Date` |
| `21420000229000011` | `null` |
| `§ 01 19800115 12345 6` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Characters` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Length` | too few or too many characters once separators are removed | `1011980011512345` |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Date` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SenegalCarteDIdentiteBiometriqueCedeao.Validate(string) : SenegalCarteDIdentiteBiometriqueCedeaoError?` | Check a value; on failure, name the rule it broke. |
| `SenegalCarteDIdentiteBiometriqueCedeao.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SenegalCarteDIdentiteBiometriqueCedeao.Compact(string) : string` | The normalized form that is validated and stored. |
| `SenegalCarteDIdentiteBiometriqueCedeao` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SenegalCarteDIdentiteBiometriqueCedeaoError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SenegalCarteDIdentiteBiometriqueCedeao.Describe(SenegalCarteDIdentiteBiometriqueCedeaoError) : string` | A fixed description of each error kind. |
| `SenegalCarteDIdentiteBiometriqueCedeaoException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
