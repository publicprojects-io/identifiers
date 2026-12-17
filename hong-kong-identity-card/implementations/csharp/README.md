# PublicProjects.HongKongIdentityCard

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.HongKongIdentityCard
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
HongKongIdentityCard.Validate("A123456(3)"); // null
HongKongIdentityCard.IsValid("A123456(3)"); // true

// A malformed value fails with the rule it broke.
HongKongIdentityCard.Validate("\u00a7123456(3)"); // HongKongIdentityCardError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "A123456(3)";
if (HongKongIdentityCard.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(HongKongIdentityCard.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(HongKongIdentityCardError error) => error switch
{
        HongKongIdentityCardError.Characters => "This number contains characters that are not allowed.",
        HongKongIdentityCardError.Length => "This number has the wrong number of characters.",
        HongKongIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
        HongKongIdentityCardError.Date => "The date of birth in this number is not a real date.",
        HongKongIdentityCardError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = HongKongIdentityCard.Validate("\u00a7123456(3)");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(HongKongIdentityCard id) => $"stored {id.Value.Length} characters";

var id = HongKongIdentityCard.Parse("A123456(3)");
Assert.Equal("A1234563", id.Value);
Assert.Equal("stored 8 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("A1234563", HongKongIdentityCard.Compact("A123456(3)"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["A123456(3)", "\u00a7123456(3)", ""];
var accepted = inputs.Where(HongKongIdentityCard.IsValid).ToArray();
Assert.Equal(new[] { "A123456(3)" }, accepted);

var problems = inputs.Select(HongKongIdentityCard.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<HongKongIdentityCardException>(() => HongKongIdentityCard.Parse("\u00a7123456(3)"));
Assert.Equal(HongKongIdentityCardError.Characters, thrown.Error);
Assert.False(HongKongIdentityCard.TryParse("\u00a7123456(3)", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `null` |
| `A1234563` | `null` |
| `A123456(4)` | `HongKongIdentityCardError.Checksum` |
| `123456AB(3)` | `HongKongIdentityCardError.Structure` |
| `A12345(3)` | `HongKongIdentityCardError.Length` |
| `a123456(3)` | `HongKongIdentityCardError.Characters` |
| `AB123402(A)` | `null` |
| `A123404(0)` | `null` |
| `ABC12345(6)` | `HongKongIdentityCardError.Structure` |
| `A123456(B)` | `HongKongIdentityCardError.Structure` |
| `§123456(3)` | `HongKongIdentityCardError.Characters` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `HongKongIdentityCardError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `HongKongIdentityCardError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `HongKongIdentityCardError.Length` | too few or too many characters once separators are removed | `A12345(3)` |
| `HongKongIdentityCardError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `HongKongIdentityCard.Validate(string) : HongKongIdentityCardError?` | Check a value; on failure, name the rule it broke. |
| `HongKongIdentityCard.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `HongKongIdentityCard.Compact(string) : string` | The normalized form that is validated and stored. |
| `HongKongIdentityCard` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `HongKongIdentityCardError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `HongKongIdentityCard.Describe(HongKongIdentityCardError) : string` | A fixed description of each error kind. |
| `HongKongIdentityCardException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
