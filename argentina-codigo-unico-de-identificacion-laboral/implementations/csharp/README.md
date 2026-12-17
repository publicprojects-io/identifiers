# PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral

Validate the **Unique Labour Identification Code (CUIL)** of **Argentina** — Código Único de Identificación Laboral (CUIL) (Argentina) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust): same rules, same results.

## Introduction

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

**Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

| | |
|---|---|
| Country | Argentina, ISO 3166 code `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate("20-12345678-6"); // null
ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid("20-12345678-6"); // true

// A malformed value fails with the rule it broke.
ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate("\u00a70-12345678-6"); // ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "20-12345678-6";
if (ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(ArgentinaCodigoUnicoDeIdentificacionLaboralError error) => error switch
{
        ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters => "This number contains characters that are not allowed.",
        ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length => "This number has the wrong number of characters.",
        ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum => "This number looks mistyped: its check digit does not match.",
        ArgentinaCodigoUnicoDeIdentificacionLaboralError.Date => "The date of birth in this number is not a real date.",
        ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate("\u00a70-12345678-6");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(ArgentinaCodigoUnicoDeIdentificacionLaboral id) => $"stored {id.Value.Length} characters";

var id = ArgentinaCodigoUnicoDeIdentificacionLaboral.Parse("20-12345678-6");
Assert.Equal("20123456786", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.Compact("20-12345678-6"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["20-12345678-6", "\u00a70-12345678-6", ""];
var accepted = inputs.Where(ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid).ToArray();
Assert.Equal(new[] { "20-12345678-6" }, accepted);

var problems = inputs.Select(ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<ArgentinaCodigoUnicoDeIdentificacionLaboralException>(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.Parse("\u00a70-12345678-6"));
Assert.Equal(ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters, thrown.Error);
Assert.False(ArgentinaCodigoUnicoDeIdentificacionLaboral.TryParse("\u00a70-12345678-6", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `20-12345678-6` | `null` |
| `2012345678` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length` |
| `00123456786` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure` |
| `30123456786` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum` |
| `§0-12345678-6` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters` |

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Validation rules

Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0-12345678-6` |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length` | too few or too many characters once separators are removed | `2012345678` |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00123456786` |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `30123456786` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate(string) : ArgentinaCodigoUnicoDeIdentificacionLaboralError?` | Check a value; on failure, name the rule it broke. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.Compact(string) : string` | The normalized form that is validated and stored. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboral.Describe(ArgentinaCodigoUnicoDeIdentificacionLaboralError) : string` | A fixed description of each error kind. |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `argentina-codigo-unico-de-identificacion-laboral` for every input.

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

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- [Specification](spec/index.md)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
