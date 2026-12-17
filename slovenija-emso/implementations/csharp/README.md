# PublicProjects.SlovenijaEmso

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.SlovenijaEmso
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
SlovenijaEmso.Validate("0101006500006"); // null
SlovenijaEmso.IsValid("0101006500006"); // true

// A malformed value fails with the rule it broke.
SlovenijaEmso.Validate("\u00a7101006500006"); // SlovenijaEmsoError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "0101006500006";
if (SlovenijaEmso.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(SlovenijaEmso.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(SlovenijaEmsoError error) => error switch
{
        SlovenijaEmsoError.Characters => "This number contains characters that are not allowed.",
        SlovenijaEmsoError.Length => "This number has the wrong number of characters.",
        SlovenijaEmsoError.Checksum => "This number looks mistyped: its check digit does not match.",
        SlovenijaEmsoError.Date => "The date of birth in this number is not a real date.",
        SlovenijaEmsoError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = SlovenijaEmso.Validate("\u00a7101006500006");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(SlovenijaEmso id) => $"stored {id.Value.Length} characters";

var id = SlovenijaEmso.Parse("0101006500006");
Assert.Equal("0101006500006", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("0101006500006", SlovenijaEmso.Compact("0101006500006"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["0101006500006", "\u00a7101006500006", ""];
var accepted = inputs.Where(SlovenijaEmso.IsValid).ToArray();
Assert.Equal(new[] { "0101006500006" }, accepted);

var problems = inputs.Select(SlovenijaEmso.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<SlovenijaEmsoException>(() => SlovenijaEmso.Parse("\u00a7101006500006"));
Assert.Equal(SlovenijaEmsoError.Characters, thrown.Error);
Assert.False(SlovenijaEmso.TryParse("\u00a7101006500006", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0101006500006` | `null` |
| `0101006500007` | `SlovenijaEmsoError.Checksum` |
| `3102006500006` | `SlovenijaEmsoError.Date` |
| `010100650000` | `SlovenijaEmsoError.Length` |
| `010100650000x` | `SlovenijaEmsoError.Characters` |
| `2902000500004` | `null` |
| `0101006500030` | `null` |
| `0101006500090` | `SlovenijaEmsoError.Checksum` |
| `2902900500004` | `SlovenijaEmsoError.Date` |
| `§101006500006` | `SlovenijaEmsoError.Characters` |

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SlovenijaEmsoError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `SlovenijaEmsoError.Length` | too few or too many characters once separators are removed | `010100650000` |
| `SlovenijaEmsoError.Date` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `SlovenijaEmsoError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `SlovenijaEmso.Validate(string) : SlovenijaEmsoError?` | Check a value; on failure, name the rule it broke. |
| `SlovenijaEmso.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `SlovenijaEmso.Compact(string) : string` | The normalized form that is validated and stored. |
| `SlovenijaEmso` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `SlovenijaEmsoError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `SlovenijaEmso.Describe(SlovenijaEmsoError) : string` | A fixed description of each error kind. |
| `SlovenijaEmsoException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `slovenija-emso` for every input.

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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
