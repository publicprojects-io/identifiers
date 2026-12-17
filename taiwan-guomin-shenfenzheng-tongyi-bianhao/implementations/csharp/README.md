# PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
TaiwanGuominShenfenzhengTongyiBianhao.Validate("A123456789"); // null
TaiwanGuominShenfenzhengTongyiBianhao.IsValid("A123456789"); // true

// A malformed value fails with the rule it broke.
TaiwanGuominShenfenzhengTongyiBianhao.Validate("\u00a7123456789"); // TaiwanGuominShenfenzhengTongyiBianhaoError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "A123456789";
if (TaiwanGuominShenfenzhengTongyiBianhao.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(TaiwanGuominShenfenzhengTongyiBianhao.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(TaiwanGuominShenfenzhengTongyiBianhaoError error) => error switch
{
        TaiwanGuominShenfenzhengTongyiBianhaoError.Characters => "This number contains characters that are not allowed.",
        TaiwanGuominShenfenzhengTongyiBianhaoError.Length => "This number has the wrong number of characters.",
        TaiwanGuominShenfenzhengTongyiBianhaoError.Checksum => "This number looks mistyped: its check digit does not match.",
        TaiwanGuominShenfenzhengTongyiBianhaoError.Date => "The date of birth in this number is not a real date.",
        TaiwanGuominShenfenzhengTongyiBianhaoError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = TaiwanGuominShenfenzhengTongyiBianhao.Validate("\u00a7123456789");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(TaiwanGuominShenfenzhengTongyiBianhao id) => $"stored {id.Value.Length} characters";

var id = TaiwanGuominShenfenzhengTongyiBianhao.Parse("A123456789");
Assert.Equal("A123456789", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("A123456789", TaiwanGuominShenfenzhengTongyiBianhao.Compact("A123456789"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["A123456789", "\u00a7123456789", ""];
var accepted = inputs.Where(TaiwanGuominShenfenzhengTongyiBianhao.IsValid).ToArray();
Assert.Equal(new[] { "A123456789" }, accepted);

var problems = inputs.Select(TaiwanGuominShenfenzhengTongyiBianhao.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<TaiwanGuominShenfenzhengTongyiBianhaoException>(() => TaiwanGuominShenfenzhengTongyiBianhao.Parse("\u00a7123456789"));
Assert.Equal(TaiwanGuominShenfenzhengTongyiBianhaoError.Characters, thrown.Error);
Assert.False(TaiwanGuominShenfenzhengTongyiBianhao.TryParse("\u00a7123456789", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456789` | `null` |
| `A12345678` | `TaiwanGuominShenfenzhengTongyiBianhaoError.Length` |
| `0123456789` | `TaiwanGuominShenfenzhengTongyiBianhaoError.Structure` |
| `B123456789` | `TaiwanGuominShenfenzhengTongyiBianhaoError.Checksum` |
| `§123456789` | `TaiwanGuominShenfenzhengTongyiBianhaoError.Characters` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `TaiwanGuominShenfenzhengTongyiBianhaoError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `TaiwanGuominShenfenzhengTongyiBianhaoError.Length` | too few or too many characters once separators are removed | `A12345678` |
| `TaiwanGuominShenfenzhengTongyiBianhaoError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `TaiwanGuominShenfenzhengTongyiBianhaoError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TaiwanGuominShenfenzhengTongyiBianhao.Validate(string) : TaiwanGuominShenfenzhengTongyiBianhaoError?` | Check a value; on failure, name the rule it broke. |
| `TaiwanGuominShenfenzhengTongyiBianhao.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `TaiwanGuominShenfenzhengTongyiBianhao.Compact(string) : string` | The normalized form that is validated and stored. |
| `TaiwanGuominShenfenzhengTongyiBianhao` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `TaiwanGuominShenfenzhengTongyiBianhaoError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `TaiwanGuominShenfenzhengTongyiBianhao.Describe(TaiwanGuominShenfenzhengTongyiBianhaoError) : string` | A fixed description of each error kind. |
| `TaiwanGuominShenfenzhengTongyiBianhaoException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao` for every input.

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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
