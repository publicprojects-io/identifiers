# PublicProjects.ColombiaCedulaDeCiudadania

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`colombia-cedula-de-ciudadania`](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania/tree/main/implementations/rust): same rules, same results.

## Introduction

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.ColombiaCedulaDeCiudadania
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
ColombiaCedulaDeCiudadania.Validate("1.020.304.050"); // null
ColombiaCedulaDeCiudadania.IsValid("1.020.304.050"); // true

// A malformed value fails with the rule it broke.
ColombiaCedulaDeCiudadania.Validate("\u00a7.020.304.050"); // ColombiaCedulaDeCiudadaniaError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1.020.304.050";
if (ColombiaCedulaDeCiudadania.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(ColombiaCedulaDeCiudadania.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(ColombiaCedulaDeCiudadaniaError error) => error switch
{
        ColombiaCedulaDeCiudadaniaError.Characters => "This number contains characters that are not allowed.",
        ColombiaCedulaDeCiudadaniaError.Length => "This number has the wrong number of characters.",
        ColombiaCedulaDeCiudadaniaError.Checksum => "This number looks mistyped: its check digit does not match.",
        ColombiaCedulaDeCiudadaniaError.Date => "The date of birth in this number is not a real date.",
        ColombiaCedulaDeCiudadaniaError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = ColombiaCedulaDeCiudadania.Validate("\u00a7.020.304.050");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(ColombiaCedulaDeCiudadania id) => $"stored {id.Value.Length} characters";

var id = ColombiaCedulaDeCiudadania.Parse("1.020.304.050");
Assert.Equal("1020304050", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1020304050", ColombiaCedulaDeCiudadania.Compact("1.020.304.050"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1.020.304.050", "\u00a7.020.304.050", ""];
var accepted = inputs.Where(ColombiaCedulaDeCiudadania.IsValid).ToArray();
Assert.Equal(new[] { "1.020.304.050" }, accepted);

var problems = inputs.Select(ColombiaCedulaDeCiudadania.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<ColombiaCedulaDeCiudadaniaException>(() => ColombiaCedulaDeCiudadania.Parse("\u00a7.020.304.050"));
Assert.Equal(ColombiaCedulaDeCiudadaniaError.Characters, thrown.Error);
Assert.False(ColombiaCedulaDeCiudadania.TryParse("\u00a7.020.304.050", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1.020.304.050` | `null` |
| `10203040500` | `ColombiaCedulaDeCiudadaniaError.Length` |
| `§.020.304.050` | `ColombiaCedulaDeCiudadaniaError.Characters` |

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Validation rules

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ColombiaCedulaDeCiudadaniaError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§.020.304.050` |
| `ColombiaCedulaDeCiudadaniaError.Length` | too few or too many characters once separators are removed | `10203040500` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ColombiaCedulaDeCiudadania.Validate(string) : ColombiaCedulaDeCiudadaniaError?` | Check a value; on failure, name the rule it broke. |
| `ColombiaCedulaDeCiudadania.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `ColombiaCedulaDeCiudadania.Compact(string) : string` | The normalized form that is validated and stored. |
| `ColombiaCedulaDeCiudadania` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `ColombiaCedulaDeCiudadaniaError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `ColombiaCedulaDeCiudadania.Describe(ColombiaCedulaDeCiudadaniaError) : string` | A fixed description of each error kind. |
| `ColombiaCedulaDeCiudadaniaException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `colombia-cedula-de-ciudadania` for every input.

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

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
