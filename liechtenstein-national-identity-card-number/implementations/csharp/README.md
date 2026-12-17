# PublicProjects.LiechtensteinNationalIdentityCardNumber

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.LiechtensteinNationalIdentityCardNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
LiechtensteinNationalIdentityCardNumber.Validate("ID022143586"); // null
LiechtensteinNationalIdentityCardNumber.IsValid("ID022143586"); // true

// A malformed value fails with the rule it broke.
LiechtensteinNationalIdentityCardNumber.Validate("\u00a7D022143586"); // LiechtensteinNationalIdentityCardNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "ID022143586";
if (LiechtensteinNationalIdentityCardNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(LiechtensteinNationalIdentityCardNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(LiechtensteinNationalIdentityCardNumberError error) => error switch
{
        LiechtensteinNationalIdentityCardNumberError.Characters => "This number contains characters that are not allowed.",
        LiechtensteinNationalIdentityCardNumberError.Length => "This number has the wrong number of characters.",
        LiechtensteinNationalIdentityCardNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        LiechtensteinNationalIdentityCardNumberError.Date => "The date of birth in this number is not a real date.",
        LiechtensteinNationalIdentityCardNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = LiechtensteinNationalIdentityCardNumber.Validate("\u00a7D022143586");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(LiechtensteinNationalIdentityCardNumber id) => $"stored {id.Value.Length} characters";

var id = LiechtensteinNationalIdentityCardNumber.Parse("ID022143586");
Assert.Equal("ID022143586", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("ID022143586", LiechtensteinNationalIdentityCardNumber.Compact("ID022143586"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["ID022143586", "\u00a7D022143586", ""];
var accepted = inputs.Where(LiechtensteinNationalIdentityCardNumber.IsValid).ToArray();
Assert.Equal(new[] { "ID022143586" }, accepted);

var problems = inputs.Select(LiechtensteinNationalIdentityCardNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<LiechtensteinNationalIdentityCardNumberException>(() => LiechtensteinNationalIdentityCardNumber.Parse("\u00a7D022143586"));
Assert.Equal(LiechtensteinNationalIdentityCardNumberError.Characters, thrown.Error);
Assert.False(LiechtensteinNationalIdentityCardNumber.TryParse("\u00a7D022143586", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ID022143586` | `null` |
| `ID0221435860` | `LiechtensteinNationalIdentityCardNumberError.Length` |
| `0D022143586` | `LiechtensteinNationalIdentityCardNumberError.Structure` |
| `§D022143586` | `LiechtensteinNationalIdentityCardNumberError.Characters` |

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Validation rules

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LiechtensteinNationalIdentityCardNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§D022143586` |
| `LiechtensteinNationalIdentityCardNumberError.Length` | too few or too many characters once separators are removed | `ID0221435860` |
| `LiechtensteinNationalIdentityCardNumberError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0D022143586` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `LiechtensteinNationalIdentityCardNumber.Validate(string) : LiechtensteinNationalIdentityCardNumberError?` | Check a value; on failure, name the rule it broke. |
| `LiechtensteinNationalIdentityCardNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `LiechtensteinNationalIdentityCardNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `LiechtensteinNationalIdentityCardNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `LiechtensteinNationalIdentityCardNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `LiechtensteinNationalIdentityCardNumber.Describe(LiechtensteinNationalIdentityCardNumberError) : string` | A fixed description of each error kind. |
| `LiechtensteinNationalIdentityCardNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `liechtenstein-national-identity-card-number` for every input.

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

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- [Specification](spec/index.md)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
