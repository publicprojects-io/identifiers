# PublicProjects.BelgiqueNumeroDeRegistreNational

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.BelgiqueNumeroDeRegistreNational
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
BelgiqueNumeroDeRegistreNational.Validate("85.07.30-033.28"); // null
BelgiqueNumeroDeRegistreNational.IsValid("85.07.30-033.28"); // true

// A malformed value fails with the rule it broke.
BelgiqueNumeroDeRegistreNational.Validate("\u00a75.07.30-033.28"); // BelgiqueNumeroDeRegistreNationalError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "85.07.30-033.28";
if (BelgiqueNumeroDeRegistreNational.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(BelgiqueNumeroDeRegistreNational.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(BelgiqueNumeroDeRegistreNationalError error) => error switch
{
        BelgiqueNumeroDeRegistreNationalError.Characters => "This number contains characters that are not allowed.",
        BelgiqueNumeroDeRegistreNationalError.Length => "This number has the wrong number of characters.",
        BelgiqueNumeroDeRegistreNationalError.Checksum => "This number looks mistyped: its check digit does not match.",
        BelgiqueNumeroDeRegistreNationalError.Date => "The date of birth in this number is not a real date.",
        BelgiqueNumeroDeRegistreNationalError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = BelgiqueNumeroDeRegistreNational.Validate("\u00a75.07.30-033.28");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(BelgiqueNumeroDeRegistreNational id) => $"stored {id.Value.Length} characters";

var id = BelgiqueNumeroDeRegistreNational.Parse("85.07.30-033.28");
Assert.Equal("85073003328", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("85073003328", BelgiqueNumeroDeRegistreNational.Compact("85.07.30-033.28"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["85.07.30-033.28", "\u00a75.07.30-033.28", ""];
var accepted = inputs.Where(BelgiqueNumeroDeRegistreNational.IsValid).ToArray();
Assert.Equal(new[] { "85.07.30-033.28" }, accepted);

var problems = inputs.Select(BelgiqueNumeroDeRegistreNational.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<BelgiqueNumeroDeRegistreNationalException>(() => BelgiqueNumeroDeRegistreNational.Parse("\u00a75.07.30-033.28"));
Assert.Equal(BelgiqueNumeroDeRegistreNationalError.Characters, thrown.Error);
Assert.False(BelgiqueNumeroDeRegistreNational.TryParse("\u00a75.07.30-033.28", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `null` |
| `85.07.30-033.29` | `BelgiqueNumeroDeRegistreNationalError.Checksum` |
| `85.19.30-033.28` | `BelgiqueNumeroDeRegistreNationalError.Date` |
| `85.07.32-033.28` | `BelgiqueNumeroDeRegistreNationalError.Date` |
| `85.07.30-000.28` | `BelgiqueNumeroDeRegistreNationalError.Structure` |
| `85.07.30-033.2` | `BelgiqueNumeroDeRegistreNationalError.Length` |
| `85.07.30-033.2x` | `BelgiqueNumeroDeRegistreNationalError.Characters` |
| `20.01.01-001.37` | `null` |
| `00.01.01-001.05` | `null` |
| `85.27.30-033.71` | `null` |
| `85.47.30-033.17` | `null` |
| `85.00.00-001.38` | `null` |
| `85.13.01-001.00` | `BelgiqueNumeroDeRegistreNationalError.Date` |
| `85.07.30-000.61` | `BelgiqueNumeroDeRegistreNationalError.Structure` |
| `§5.07.30-033.28` | `BelgiqueNumeroDeRegistreNationalError.Characters` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BelgiqueNumeroDeRegistreNationalError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `BelgiqueNumeroDeRegistreNationalError.Length` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `BelgiqueNumeroDeRegistreNationalError.Date` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `BelgiqueNumeroDeRegistreNationalError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `BelgiqueNumeroDeRegistreNationalError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BelgiqueNumeroDeRegistreNational.Validate(string) : BelgiqueNumeroDeRegistreNationalError?` | Check a value; on failure, name the rule it broke. |
| `BelgiqueNumeroDeRegistreNational.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `BelgiqueNumeroDeRegistreNational.Compact(string) : string` | The normalized form that is validated and stored. |
| `BelgiqueNumeroDeRegistreNational` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `BelgiqueNumeroDeRegistreNationalError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `BelgiqueNumeroDeRegistreNational.Describe(BelgiqueNumeroDeRegistreNationalError) : string` | A fixed description of each error kind. |
| `BelgiqueNumeroDeRegistreNationalException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
