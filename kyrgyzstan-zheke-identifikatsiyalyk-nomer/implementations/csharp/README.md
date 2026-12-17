# PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate("21501199010012"); // null
KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid("21501199010012"); // true

// A malformed value fails with the rule it broke.
KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate("\u00a71501199010012"); // KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "21501199010012";
if (KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(KyrgyzstanZhekeIdentifikatsiyalykNomerError error) => error switch
{
        KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters => "This number contains characters that are not allowed.",
        KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length => "This number has the wrong number of characters.",
        KyrgyzstanZhekeIdentifikatsiyalykNomerError.Checksum => "This number looks mistyped: its check digit does not match.",
        KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date => "The date of birth in this number is not a real date.",
        KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate("\u00a71501199010012");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(KyrgyzstanZhekeIdentifikatsiyalykNomer id) => $"stored {id.Value.Length} characters";

var id = KyrgyzstanZhekeIdentifikatsiyalykNomer.Parse("21501199010012");
Assert.Equal("21501199010012", id.Value);
Assert.Equal("stored 14 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("21501199010012", KyrgyzstanZhekeIdentifikatsiyalykNomer.Compact("21501199010012"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["21501199010012", "\u00a71501199010012", ""];
var accepted = inputs.Where(KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid).ToArray();
Assert.Equal(new[] { "21501199010012" }, accepted);

var problems = inputs.Select(KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<KyrgyzstanZhekeIdentifikatsiyalykNomerException>(() => KyrgyzstanZhekeIdentifikatsiyalykNomer.Parse("\u00a71501199010012"));
Assert.Equal(KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters, thrown.Error);
Assert.False(KyrgyzstanZhekeIdentifikatsiyalykNomer.TryParse("\u00a71501199010012", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `21501199010012` | `null` |
| `2150119901001` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length` |
| `01501199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure` |
| `23002199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date` |
| `12902200050011` | `null` |
| `§1501199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters` |

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Validation rules

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1501199010012` |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length` | too few or too many characters once separators are removed | `2150119901001` |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01501199010012` |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date` | the embedded date of birth is not a real calendar date | `23002199010012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate(string) : KyrgyzstanZhekeIdentifikatsiyalykNomerError?` | Check a value; on failure, name the rule it broke. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomer.Compact(string) : string` | The normalized form that is validated and stored. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomer.Describe(KyrgyzstanZhekeIdentifikatsiyalykNomerError) : string` | A fixed description of each error kind. |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer` for every input.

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
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
