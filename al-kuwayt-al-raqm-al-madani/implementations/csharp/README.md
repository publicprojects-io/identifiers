# PublicProjects.AlKuwaytAlRaqmAlMadani

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.AlKuwaytAlRaqmAlMadani
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
AlKuwaytAlRaqmAlMadani.Validate("290011501239"); // null
AlKuwaytAlRaqmAlMadani.IsValid("290011501239"); // true

// A malformed value fails with the rule it broke.
AlKuwaytAlRaqmAlMadani.Validate("\u00a790011501239"); // AlKuwaytAlRaqmAlMadaniError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "290011501239";
if (AlKuwaytAlRaqmAlMadani.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(AlKuwaytAlRaqmAlMadani.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(AlKuwaytAlRaqmAlMadaniError error) => error switch
{
        AlKuwaytAlRaqmAlMadaniError.Characters => "This number contains characters that are not allowed.",
        AlKuwaytAlRaqmAlMadaniError.Length => "This number has the wrong number of characters.",
        AlKuwaytAlRaqmAlMadaniError.Checksum => "This number looks mistyped: its check digit does not match.",
        AlKuwaytAlRaqmAlMadaniError.Date => "The date of birth in this number is not a real date.",
        AlKuwaytAlRaqmAlMadaniError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = AlKuwaytAlRaqmAlMadani.Validate("\u00a790011501239");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(AlKuwaytAlRaqmAlMadani id) => $"stored {id.Value.Length} characters";

var id = AlKuwaytAlRaqmAlMadani.Parse("290011501239");
Assert.Equal("290011501239", id.Value);
Assert.Equal("stored 12 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("290011501239", AlKuwaytAlRaqmAlMadani.Compact("290011501239"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["290011501239", "\u00a790011501239", ""];
var accepted = inputs.Where(AlKuwaytAlRaqmAlMadani.IsValid).ToArray();
Assert.Equal(new[] { "290011501239" }, accepted);

var problems = inputs.Select(AlKuwaytAlRaqmAlMadani.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<AlKuwaytAlRaqmAlMadaniException>(() => AlKuwaytAlRaqmAlMadani.Parse("\u00a790011501239"));
Assert.Equal(AlKuwaytAlRaqmAlMadaniError.Characters, thrown.Error);
Assert.False(AlKuwaytAlRaqmAlMadani.TryParse("\u00a790011501239", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `null` |
| `29001150123` | `AlKuwaytAlRaqmAlMadaniError.Length` |
| `190011501239` | `AlKuwaytAlRaqmAlMadaniError.Structure` |
| `290013501239` | `AlKuwaytAlRaqmAlMadaniError.Date` |
| `290011501238` | `AlKuwaytAlRaqmAlMadaniError.Checksum` |
| `290011501247` | `null` |
| `000000000027` | `AlKuwaytAlRaqmAlMadaniError.Structure` |
| `§90011501239` | `AlKuwaytAlRaqmAlMadaniError.Characters` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AlKuwaytAlRaqmAlMadaniError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `AlKuwaytAlRaqmAlMadaniError.Length` | too few or too many characters once separators are removed | `29001150123` |
| `AlKuwaytAlRaqmAlMadaniError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `AlKuwaytAlRaqmAlMadaniError.Date` | the embedded date of birth is not a real calendar date | `290013501239` |
| `AlKuwaytAlRaqmAlMadaniError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AlKuwaytAlRaqmAlMadani.Validate(string) : AlKuwaytAlRaqmAlMadaniError?` | Check a value; on failure, name the rule it broke. |
| `AlKuwaytAlRaqmAlMadani.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `AlKuwaytAlRaqmAlMadani.Compact(string) : string` | The normalized form that is validated and stored. |
| `AlKuwaytAlRaqmAlMadani` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `AlKuwaytAlRaqmAlMadaniError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `AlKuwaytAlRaqmAlMadani.Describe(AlKuwaytAlRaqmAlMadaniError) : string` | A fixed description of each error kind. |
| `AlKuwaytAlRaqmAlMadaniException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
