# PublicProjects.CostaRicaCedulaDeIdentidad

Validate the **Identity Card Number** of **Costa Rica** — Cédula de Identidad (Cédula de Persona Física) (Costa Rica) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

| | |
|---|---|
| Country | Costa Rica, ISO 3166 code `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.CostaRicaCedulaDeIdentidad
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
CostaRicaCedulaDeIdentidad.Validate("1-0613-0584"); // null
CostaRicaCedulaDeIdentidad.IsValid("1-0613-0584"); // true

// A malformed value fails with the rule it broke.
CostaRicaCedulaDeIdentidad.Validate("\u00a7-0613-0584"); // CostaRicaCedulaDeIdentidadError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1-0613-0584";
if (CostaRicaCedulaDeIdentidad.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(CostaRicaCedulaDeIdentidad.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(CostaRicaCedulaDeIdentidadError error) => error switch
{
        CostaRicaCedulaDeIdentidadError.Characters => "This number contains characters that are not allowed.",
        CostaRicaCedulaDeIdentidadError.Length => "This number has the wrong number of characters.",
        CostaRicaCedulaDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
        CostaRicaCedulaDeIdentidadError.Date => "The date of birth in this number is not a real date.",
        CostaRicaCedulaDeIdentidadError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = CostaRicaCedulaDeIdentidad.Validate("\u00a7-0613-0584");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(CostaRicaCedulaDeIdentidad id) => $"stored {id.Value.Length} characters";

var id = CostaRicaCedulaDeIdentidad.Parse("1-0613-0584");
Assert.Equal("106130584", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("106130584", CostaRicaCedulaDeIdentidad.Compact("1-0613-0584"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1-0613-0584", "\u00a7-0613-0584", ""];
var accepted = inputs.Where(CostaRicaCedulaDeIdentidad.IsValid).ToArray();
Assert.Equal(new[] { "1-0613-0584" }, accepted);

var problems = inputs.Select(CostaRicaCedulaDeIdentidad.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<CostaRicaCedulaDeIdentidadException>(() => CostaRicaCedulaDeIdentidad.Parse("\u00a7-0613-0584"));
Assert.Equal(CostaRicaCedulaDeIdentidadError.Characters, thrown.Error);
Assert.False(CostaRicaCedulaDeIdentidad.TryParse("\u00a7-0613-0584", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-0613-0584` | `null` |
| `1-613-584` | `null` |
| `0106130584` | `null` |
| `0006130584` | `CostaRicaCedulaDeIdentidadError.Structure` |
| `10613058` | `CostaRicaCedulaDeIdentidadError.Length` |
| `§-0613-0584` | `CostaRicaCedulaDeIdentidadError.Characters` |

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Validation rules

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `CostaRicaCedulaDeIdentidadError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-0613-0584` |
| `CostaRicaCedulaDeIdentidadError.Length` | too few or too many characters once separators are removed | `10613058` |
| `CostaRicaCedulaDeIdentidadError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0006130584` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CostaRicaCedulaDeIdentidad.Validate(string) : CostaRicaCedulaDeIdentidadError?` | Check a value; on failure, name the rule it broke. |
| `CostaRicaCedulaDeIdentidad.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `CostaRicaCedulaDeIdentidad.Compact(string) : string` | The normalized form that is validated and stored. |
| `CostaRicaCedulaDeIdentidad` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `CostaRicaCedulaDeIdentidadError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `CostaRicaCedulaDeIdentidad.Describe(CostaRicaCedulaDeIdentidadError) : string` | A fixed description of each error kind. |
| `CostaRicaCedulaDeIdentidadException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `costa-rica-cedula-de-identidad` for every input.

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

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- [Specification](spec/index.md)
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
