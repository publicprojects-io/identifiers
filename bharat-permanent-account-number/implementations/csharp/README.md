# PublicProjects.BharatPermanentAccountNumber

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.BharatPermanentAccountNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
BharatPermanentAccountNumber.Validate("ABCPE1234F"); // null
BharatPermanentAccountNumber.IsValid("ABCPE1234F"); // true

// A malformed value fails with the rule it broke.
BharatPermanentAccountNumber.Validate("\u00a7BCPE1234F"); // BharatPermanentAccountNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "ABCPE1234F";
if (BharatPermanentAccountNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(BharatPermanentAccountNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(BharatPermanentAccountNumberError error) => error switch
{
        BharatPermanentAccountNumberError.Characters => "This number contains characters that are not allowed.",
        BharatPermanentAccountNumberError.Length => "This number has the wrong number of characters.",
        BharatPermanentAccountNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        BharatPermanentAccountNumberError.Date => "The date of birth in this number is not a real date.",
        BharatPermanentAccountNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = BharatPermanentAccountNumber.Validate("\u00a7BCPE1234F");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(BharatPermanentAccountNumber id) => $"stored {id.Value.Length} characters";

var id = BharatPermanentAccountNumber.Parse("ABCPE1234F");
Assert.Equal("ABCPE1234F", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("ABCPE1234F", BharatPermanentAccountNumber.Compact("ABCPE1234F"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["ABCPE1234F", "\u00a7BCPE1234F", ""];
var accepted = inputs.Where(BharatPermanentAccountNumber.IsValid).ToArray();
Assert.Equal(new[] { "ABCPE1234F" }, accepted);

var problems = inputs.Select(BharatPermanentAccountNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<BharatPermanentAccountNumberException>(() => BharatPermanentAccountNumber.Parse("\u00a7BCPE1234F"));
Assert.Equal(BharatPermanentAccountNumberError.Characters, thrown.Error);
Assert.False(BharatPermanentAccountNumber.TryParse("\u00a7BCPE1234F", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ABCPE1234F` | `null` |
| `ABCPE1234` | `BharatPermanentAccountNumberError.Length` |
| `ABCPE12345` | `BharatPermanentAccountNumberError.Structure` |
| `ABCXE1234F` | `BharatPermanentAccountNumberError.Structure` |
| `ABCPE0000F` | `BharatPermanentAccountNumberError.Structure` |
| `ABCCE1234F` | `null` |
| `§BCPE1234F` | `BharatPermanentAccountNumberError.Characters` |

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Validation rules

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BharatPermanentAccountNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BCPE1234F` |
| `BharatPermanentAccountNumberError.Length` | too few or too many characters once separators are removed | `ABCPE1234` |
| `BharatPermanentAccountNumberError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `ABCPE12345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatPermanentAccountNumber.Validate(string) : BharatPermanentAccountNumberError?` | Check a value; on failure, name the rule it broke. |
| `BharatPermanentAccountNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `BharatPermanentAccountNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `BharatPermanentAccountNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `BharatPermanentAccountNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `BharatPermanentAccountNumber.Describe(BharatPermanentAccountNumberError) : string` | A fixed description of each error kind. |
| `BharatPermanentAccountNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `bharat-permanent-account-number` for every input.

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

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- [Specification](spec/index.md)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
