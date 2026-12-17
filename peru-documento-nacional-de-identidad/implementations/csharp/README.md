# PublicProjects.PeruDocumentoNacionalDeIdentidad

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.PeruDocumentoNacionalDeIdentidad
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
PeruDocumentoNacionalDeIdentidad.Validate("10117410-2"); // null
PeruDocumentoNacionalDeIdentidad.IsValid("10117410-2"); // true

// A malformed value fails with the rule it broke.
PeruDocumentoNacionalDeIdentidad.Validate("\u00a70117410-2"); // PeruDocumentoNacionalDeIdentidadError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "10117410-2";
if (PeruDocumentoNacionalDeIdentidad.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(PeruDocumentoNacionalDeIdentidad.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(PeruDocumentoNacionalDeIdentidadError error) => error switch
{
        PeruDocumentoNacionalDeIdentidadError.Characters => "This number contains characters that are not allowed.",
        PeruDocumentoNacionalDeIdentidadError.Length => "This number has the wrong number of characters.",
        PeruDocumentoNacionalDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
        PeruDocumentoNacionalDeIdentidadError.Date => "The date of birth in this number is not a real date.",
        PeruDocumentoNacionalDeIdentidadError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = PeruDocumentoNacionalDeIdentidad.Validate("\u00a70117410-2");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(PeruDocumentoNacionalDeIdentidad id) => $"stored {id.Value.Length} characters";

var id = PeruDocumentoNacionalDeIdentidad.Parse("10117410-2");
Assert.Equal("101174102", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("101174102", PeruDocumentoNacionalDeIdentidad.Compact("10117410-2"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["10117410-2", "\u00a70117410-2", ""];
var accepted = inputs.Where(PeruDocumentoNacionalDeIdentidad.IsValid).ToArray();
Assert.Equal(new[] { "10117410-2" }, accepted);

var problems = inputs.Select(PeruDocumentoNacionalDeIdentidad.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<PeruDocumentoNacionalDeIdentidadException>(() => PeruDocumentoNacionalDeIdentidad.Parse("\u00a70117410-2"));
Assert.Equal(PeruDocumentoNacionalDeIdentidadError.Characters, thrown.Error);
Assert.False(PeruDocumentoNacionalDeIdentidad.TryParse("\u00a70117410-2", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `null` |
| `10117410` | `null` |
| `10117410-G` | `null` |
| `10117410-3` | `PeruDocumentoNacionalDeIdentidadError.Checksum` |
| `1011741020` | `PeruDocumentoNacionalDeIdentidadError.Length` |
| `§0117410-2` | `PeruDocumentoNacionalDeIdentidadError.Characters` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PeruDocumentoNacionalDeIdentidadError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `PeruDocumentoNacionalDeIdentidadError.Length` | too few or too many characters once separators are removed | `1011741020` |
| `PeruDocumentoNacionalDeIdentidadError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PeruDocumentoNacionalDeIdentidad.Validate(string) : PeruDocumentoNacionalDeIdentidadError?` | Check a value; on failure, name the rule it broke. |
| `PeruDocumentoNacionalDeIdentidad.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `PeruDocumentoNacionalDeIdentidad.Compact(string) : string` | The normalized form that is validated and stored. |
| `PeruDocumentoNacionalDeIdentidad` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `PeruDocumentoNacionalDeIdentidadError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `PeruDocumentoNacionalDeIdentidad.Describe(PeruDocumentoNacionalDeIdentidadError) : string` | A fixed description of each error kind. |
| `PeruDocumentoNacionalDeIdentidadException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
