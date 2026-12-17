# PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi

Validate the **Taxpayer Identification Number (VOEN)** of **Azerbaijan** — Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) (Azərbaycan) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](https://github.com/publicprojects-io/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Where to find it:** Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate("1400057421"); // null
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid("1400057421"); // true

// A malformed value fails with the rule it broke.
AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate("\u00a7400057421"); // AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1400057421";
if (AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError error) => error switch
{
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters => "This number contains characters that are not allowed.",
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length => "This number has the wrong number of characters.",
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Checksum => "This number looks mistyped: its check digit does not match.",
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Date => "The date of birth in this number is not a real date.",
        AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate("\u00a7400057421");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi id) => $"stored {id.Value.Length} characters";

var id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Parse("1400057421");
Assert.Equal("1400057421", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1400057421", AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Compact("1400057421"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1400057421", "\u00a7400057421", ""];
var accepted = inputs.Where(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid).ToArray();
Assert.Equal(new[] { "1400057421" }, accepted);

var problems = inputs.Select(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<AzerbaycanVergiOdeyicisininEynilesdirmeNomresiException>(() => AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Parse("\u00a7400057421"));
Assert.Equal(AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters, thrown.Error);
Assert.False(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.TryParse("\u00a7400057421", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1400057421` | `null` |
| `140005742` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length` |
| `1400057423` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure` |
| `1525855852` | `null` |
| `§400057421` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters` |

## Format

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Validation rules

Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§400057421` |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length` | too few or too many characters once separators are removed | `140005742` |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1400057423` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate(string) : AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError?` | Check a value; on failure, name the rule it broke. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Compact(string) : string` | The normalized form that is validated and stored. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Describe(AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError) : string` | A fixed description of each error kind. |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi` for every input.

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
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
