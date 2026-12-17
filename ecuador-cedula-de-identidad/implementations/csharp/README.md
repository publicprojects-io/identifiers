# PublicProjects.EcuadorCedulaDeIdentidad

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.EcuadorCedulaDeIdentidad
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
EcuadorCedulaDeIdentidad.Validate("1710034065"); // null
EcuadorCedulaDeIdentidad.IsValid("1710034065"); // true

// A malformed value fails with the rule it broke.
EcuadorCedulaDeIdentidad.Validate("\u00a7710034065"); // EcuadorCedulaDeIdentidadError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1710034065";
if (EcuadorCedulaDeIdentidad.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(EcuadorCedulaDeIdentidad.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(EcuadorCedulaDeIdentidadError error) => error switch
{
        EcuadorCedulaDeIdentidadError.Characters => "This number contains characters that are not allowed.",
        EcuadorCedulaDeIdentidadError.Length => "This number has the wrong number of characters.",
        EcuadorCedulaDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
        EcuadorCedulaDeIdentidadError.Date => "The date of birth in this number is not a real date.",
        EcuadorCedulaDeIdentidadError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = EcuadorCedulaDeIdentidad.Validate("\u00a7710034065");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(EcuadorCedulaDeIdentidad id) => $"stored {id.Value.Length} characters";

var id = EcuadorCedulaDeIdentidad.Parse("1710034065");
Assert.Equal("1710034065", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1710034065", EcuadorCedulaDeIdentidad.Compact("1710034065"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1710034065", "\u00a7710034065", ""];
var accepted = inputs.Where(EcuadorCedulaDeIdentidad.IsValid).ToArray();
Assert.Equal(new[] { "1710034065" }, accepted);

var problems = inputs.Select(EcuadorCedulaDeIdentidad.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<EcuadorCedulaDeIdentidadException>(() => EcuadorCedulaDeIdentidad.Parse("\u00a7710034065"));
Assert.Equal(EcuadorCedulaDeIdentidadError.Characters, thrown.Error);
Assert.False(EcuadorCedulaDeIdentidad.TryParse("\u00a7710034065", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `null` |
| `1710034066` | `EcuadorCedulaDeIdentidadError.Checksum` |
| `9910034065` | `EcuadorCedulaDeIdentidadError.Structure` |
| `1760034065` | `EcuadorCedulaDeIdentidadError.Structure` |
| `171003406` | `EcuadorCedulaDeIdentidadError.Length` |
| `171003406x` | `EcuadorCedulaDeIdentidadError.Characters` |
| `3010034068` | `null` |
| `2510034065` | `EcuadorCedulaDeIdentidadError.Structure` |
| `§710034065` | `EcuadorCedulaDeIdentidadError.Characters` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `EcuadorCedulaDeIdentidadError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `EcuadorCedulaDeIdentidadError.Length` | too few or too many characters once separators are removed | `171003406` |
| `EcuadorCedulaDeIdentidadError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `EcuadorCedulaDeIdentidadError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `EcuadorCedulaDeIdentidad.Validate(string) : EcuadorCedulaDeIdentidadError?` | Check a value; on failure, name the rule it broke. |
| `EcuadorCedulaDeIdentidad.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `EcuadorCedulaDeIdentidad.Compact(string) : string` | The normalized form that is validated and stored. |
| `EcuadorCedulaDeIdentidad` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `EcuadorCedulaDeIdentidadError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `EcuadorCedulaDeIdentidad.Describe(EcuadorCedulaDeIdentidadError) : string` | A fixed description of each error kind. |
| `EcuadorCedulaDeIdentidadException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
