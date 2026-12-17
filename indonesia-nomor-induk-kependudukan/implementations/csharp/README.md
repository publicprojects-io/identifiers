# PublicProjects.IndonesiaNomorIndukKependudukan

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.IndonesiaNomorIndukKependudukan
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
IndonesiaNomorIndukKependudukan.Validate("3171 0145 0180 0001"); // null
IndonesiaNomorIndukKependudukan.IsValid("3171 0145 0180 0001"); // true

// A malformed value fails with the rule it broke.
IndonesiaNomorIndukKependudukan.Validate("\u00a7171 0145 0180 0001"); // IndonesiaNomorIndukKependudukanError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "3171 0145 0180 0001";
if (IndonesiaNomorIndukKependudukan.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(IndonesiaNomorIndukKependudukan.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(IndonesiaNomorIndukKependudukanError error) => error switch
{
        IndonesiaNomorIndukKependudukanError.Characters => "This number contains characters that are not allowed.",
        IndonesiaNomorIndukKependudukanError.Length => "This number has the wrong number of characters.",
        IndonesiaNomorIndukKependudukanError.Checksum => "This number looks mistyped: its check digit does not match.",
        IndonesiaNomorIndukKependudukanError.Date => "The date of birth in this number is not a real date.",
        IndonesiaNomorIndukKependudukanError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = IndonesiaNomorIndukKependudukan.Validate("\u00a7171 0145 0180 0001");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(IndonesiaNomorIndukKependudukan id) => $"stored {id.Value.Length} characters";

var id = IndonesiaNomorIndukKependudukan.Parse("3171 0145 0180 0001");
Assert.Equal("3171014501800001", id.Value);
Assert.Equal("stored 16 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("3171014501800001", IndonesiaNomorIndukKependudukan.Compact("3171 0145 0180 0001"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["3171 0145 0180 0001", "\u00a7171 0145 0180 0001", ""];
var accepted = inputs.Where(IndonesiaNomorIndukKependudukan.IsValid).ToArray();
Assert.Equal(new[] { "3171 0145 0180 0001" }, accepted);

var problems = inputs.Select(IndonesiaNomorIndukKependudukan.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<IndonesiaNomorIndukKependudukanException>(() => IndonesiaNomorIndukKependudukan.Parse("\u00a7171 0145 0180 0001"));
Assert.Equal(IndonesiaNomorIndukKependudukanError.Characters, thrown.Error);
Assert.False(IndonesiaNomorIndukKependudukan.TryParse("\u00a7171 0145 0180 0001", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `null` |
| `3171010110800001` | `null` |
| `3171015110800001` | `null` |
| `3171013110800001` | `null` |
| `3171011113800001` | `IndonesiaNomorIndukKependudukanError.Date` |
| `317101011080000` | `IndonesiaNomorIndukKependudukanError.Length` |
| `0071014501800001` | `IndonesiaNomorIndukKependudukanError.Structure` |
| `§171 0145 0180 0001` | `IndonesiaNomorIndukKependudukanError.Characters` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `IndonesiaNomorIndukKependudukanError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `IndonesiaNomorIndukKependudukanError.Length` | too few or too many characters once separators are removed | `317101011080000` |
| `IndonesiaNomorIndukKependudukanError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `IndonesiaNomorIndukKependudukanError.Date` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `IndonesiaNomorIndukKependudukan.Validate(string) : IndonesiaNomorIndukKependudukanError?` | Check a value; on failure, name the rule it broke. |
| `IndonesiaNomorIndukKependudukan.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `IndonesiaNomorIndukKependudukan.Compact(string) : string` | The normalized form that is validated and stored. |
| `IndonesiaNomorIndukKependudukan` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `IndonesiaNomorIndukKependudukanError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `IndonesiaNomorIndukKependudukan.Describe(IndonesiaNomorIndukKependudukanError) : string` | A fixed description of each error kind. |
| `IndonesiaNomorIndukKependudukanException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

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

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
