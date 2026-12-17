# PublicProjects.PortugalNumeroDeIdentificacaoFiscal

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.PortugalNumeroDeIdentificacaoFiscal
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
PortugalNumeroDeIdentificacaoFiscal.Validate("123456789"); // null
PortugalNumeroDeIdentificacaoFiscal.IsValid("123456789"); // true

// A malformed value fails with the rule it broke.
PortugalNumeroDeIdentificacaoFiscal.Validate("\u00a723456789"); // PortugalNumeroDeIdentificacaoFiscalError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "123456789";
if (PortugalNumeroDeIdentificacaoFiscal.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(PortugalNumeroDeIdentificacaoFiscal.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(PortugalNumeroDeIdentificacaoFiscalError error) => error switch
{
        PortugalNumeroDeIdentificacaoFiscalError.Characters => "This number contains characters that are not allowed.",
        PortugalNumeroDeIdentificacaoFiscalError.Length => "This number has the wrong number of characters.",
        PortugalNumeroDeIdentificacaoFiscalError.Checksum => "This number looks mistyped: its check digit does not match.",
        PortugalNumeroDeIdentificacaoFiscalError.Date => "The date of birth in this number is not a real date.",
        PortugalNumeroDeIdentificacaoFiscalError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = PortugalNumeroDeIdentificacaoFiscal.Validate("\u00a723456789");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(PortugalNumeroDeIdentificacaoFiscal id) => $"stored {id.Value.Length} characters";

var id = PortugalNumeroDeIdentificacaoFiscal.Parse("123456789");
Assert.Equal("123456789", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("123456789", PortugalNumeroDeIdentificacaoFiscal.Compact("123456789"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["123456789", "\u00a723456789", ""];
var accepted = inputs.Where(PortugalNumeroDeIdentificacaoFiscal.IsValid).ToArray();
Assert.Equal(new[] { "123456789" }, accepted);

var problems = inputs.Select(PortugalNumeroDeIdentificacaoFiscal.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<PortugalNumeroDeIdentificacaoFiscalException>(() => PortugalNumeroDeIdentificacaoFiscal.Parse("\u00a723456789"));
Assert.Equal(PortugalNumeroDeIdentificacaoFiscalError.Characters, thrown.Error);
Assert.False(PortugalNumeroDeIdentificacaoFiscal.TryParse("\u00a723456789", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123456789` | `null` |
| `123456788` | `PortugalNumeroDeIdentificacaoFiscalError.Checksum` |
| `12345678` | `PortugalNumeroDeIdentificacaoFiscalError.Length` |
| `12345678x` | `PortugalNumeroDeIdentificacaoFiscalError.Characters` |
| `200000080` | `null` |
| `200000020` | `null` |
| `123456780` | `PortugalNumeroDeIdentificacaoFiscalError.Checksum` |
| `§23456789` | `PortugalNumeroDeIdentificacaoFiscalError.Characters` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PortugalNumeroDeIdentificacaoFiscalError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `PortugalNumeroDeIdentificacaoFiscalError.Length` | too few or too many characters once separators are removed | `12345678` |
| `PortugalNumeroDeIdentificacaoFiscalError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PortugalNumeroDeIdentificacaoFiscal.Validate(string) : PortugalNumeroDeIdentificacaoFiscalError?` | Check a value; on failure, name the rule it broke. |
| `PortugalNumeroDeIdentificacaoFiscal.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `PortugalNumeroDeIdentificacaoFiscal.Compact(string) : string` | The normalized form that is validated and stored. |
| `PortugalNumeroDeIdentificacaoFiscal` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `PortugalNumeroDeIdentificacaoFiscalError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `PortugalNumeroDeIdentificacaoFiscal.Describe(PortugalNumeroDeIdentificacaoFiscalError) : string` | A fixed description of each error kind. |
| `PortugalNumeroDeIdentificacaoFiscalException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
