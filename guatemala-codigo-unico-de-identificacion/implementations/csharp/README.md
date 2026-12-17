# PublicProjects.GuatemalaCodigoUnicoDeIdentificacion

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.GuatemalaCodigoUnicoDeIdentificacion
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
GuatemalaCodigoUnicoDeIdentificacion.Validate("2643 13860 0101"); // null
GuatemalaCodigoUnicoDeIdentificacion.IsValid("2643 13860 0101"); // true

// A malformed value fails with the rule it broke.
GuatemalaCodigoUnicoDeIdentificacion.Validate("\u00a7643 13860 0101"); // GuatemalaCodigoUnicoDeIdentificacionError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "2643 13860 0101";
if (GuatemalaCodigoUnicoDeIdentificacion.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(GuatemalaCodigoUnicoDeIdentificacion.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(GuatemalaCodigoUnicoDeIdentificacionError error) => error switch
{
        GuatemalaCodigoUnicoDeIdentificacionError.Characters => "This number contains characters that are not allowed.",
        GuatemalaCodigoUnicoDeIdentificacionError.Length => "This number has the wrong number of characters.",
        GuatemalaCodigoUnicoDeIdentificacionError.Checksum => "This number looks mistyped: its check digit does not match.",
        GuatemalaCodigoUnicoDeIdentificacionError.Date => "The date of birth in this number is not a real date.",
        GuatemalaCodigoUnicoDeIdentificacionError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = GuatemalaCodigoUnicoDeIdentificacion.Validate("\u00a7643 13860 0101");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(GuatemalaCodigoUnicoDeIdentificacion id) => $"stored {id.Value.Length} characters";

var id = GuatemalaCodigoUnicoDeIdentificacion.Parse("2643 13860 0101");
Assert.Equal("2643138600101", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("2643138600101", GuatemalaCodigoUnicoDeIdentificacion.Compact("2643 13860 0101"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["2643 13860 0101", "\u00a7643 13860 0101", ""];
var accepted = inputs.Where(GuatemalaCodigoUnicoDeIdentificacion.IsValid).ToArray();
Assert.Equal(new[] { "2643 13860 0101" }, accepted);

var problems = inputs.Select(GuatemalaCodigoUnicoDeIdentificacion.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<GuatemalaCodigoUnicoDeIdentificacionException>(() => GuatemalaCodigoUnicoDeIdentificacion.Parse("\u00a7643 13860 0101"));
Assert.Equal(GuatemalaCodigoUnicoDeIdentificacionError.Characters, thrown.Error);
Assert.False(GuatemalaCodigoUnicoDeIdentificacion.TryParse("\u00a7643 13860 0101", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2643 13860 0101` | `null` |
| `2643138602301` | `GuatemalaCodigoUnicoDeIdentificacionError.Structure` |
| `2643138600118` | `GuatemalaCodigoUnicoDeIdentificacionError.Structure` |
| `2643138600117` | `null` |
| `264313860010` | `GuatemalaCodigoUnicoDeIdentificacionError.Length` |
| `§643 13860 0101` | `GuatemalaCodigoUnicoDeIdentificacionError.Characters` |

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Validation rules

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `GuatemalaCodigoUnicoDeIdentificacionError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§643 13860 0101` |
| `GuatemalaCodigoUnicoDeIdentificacionError.Length` | too few or too many characters once separators are removed | `264313860010` |
| `GuatemalaCodigoUnicoDeIdentificacionError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `2643138602301` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `GuatemalaCodigoUnicoDeIdentificacion.Validate(string) : GuatemalaCodigoUnicoDeIdentificacionError?` | Check a value; on failure, name the rule it broke. |
| `GuatemalaCodigoUnicoDeIdentificacion.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `GuatemalaCodigoUnicoDeIdentificacion.Compact(string) : string` | The normalized form that is validated and stored. |
| `GuatemalaCodigoUnicoDeIdentificacion` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `GuatemalaCodigoUnicoDeIdentificacionError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `GuatemalaCodigoUnicoDeIdentificacion.Describe(GuatemalaCodigoUnicoDeIdentificacionError) : string` | A fixed description of each error kind. |
| `GuatemalaCodigoUnicoDeIdentificacionException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `guatemala-codigo-unico-de-identificacion` for every input.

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

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
