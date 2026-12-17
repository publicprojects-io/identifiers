# PublicProjects.MagyarorszagTajSzam

Validate the **Social Security Identification Sign (TAJ)** of **Hungary** — Társadalombiztosítási Azonosító Jel (TAJ) (Magyarország) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

**Where to find it:** Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

| | |
|---|---|
| Country | Hungary (Magyarország), ISO 3166 code `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.MagyarorszagTajSzam
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
MagyarorszagTajSzam.Validate("111 111 110"); // null
MagyarorszagTajSzam.IsValid("111 111 110"); // true

// A malformed value fails with the rule it broke.
MagyarorszagTajSzam.Validate("\u00a711 111 110"); // MagyarorszagTajSzamError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "111 111 110";
if (MagyarorszagTajSzam.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(MagyarorszagTajSzam.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(MagyarorszagTajSzamError error) => error switch
{
        MagyarorszagTajSzamError.Characters => "This number contains characters that are not allowed.",
        MagyarorszagTajSzamError.Length => "This number has the wrong number of characters.",
        MagyarorszagTajSzamError.Checksum => "This number looks mistyped: its check digit does not match.",
        MagyarorszagTajSzamError.Date => "The date of birth in this number is not a real date.",
        MagyarorszagTajSzamError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = MagyarorszagTajSzam.Validate("\u00a711 111 110");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(MagyarorszagTajSzam id) => $"stored {id.Value.Length} characters";

var id = MagyarorszagTajSzam.Parse("111 111 110");
Assert.Equal("111111110", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("111111110", MagyarorszagTajSzam.Compact("111 111 110"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["111 111 110", "\u00a711 111 110", ""];
var accepted = inputs.Where(MagyarorszagTajSzam.IsValid).ToArray();
Assert.Equal(new[] { "111 111 110" }, accepted);

var problems = inputs.Select(MagyarorszagTajSzam.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<MagyarorszagTajSzamException>(() => MagyarorszagTajSzam.Parse("\u00a711 111 110"));
Assert.Equal(MagyarorszagTajSzamError.Characters, thrown.Error);
Assert.False(MagyarorszagTajSzam.TryParse("\u00a711 111 110", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111 111 110` | `null` |
| `123 456 788` | `null` |
| `123 456 789` | `MagyarorszagTajSzamError.Checksum` |
| `123 456 78` | `MagyarorszagTajSzamError.Length` |
| `123 456 78x` | `MagyarorszagTajSzamError.Characters` |
| `111 111 111` | `MagyarorszagTajSzamError.Checksum` |
| `§11 111 110` | `MagyarorszagTajSzamError.Characters` |

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Validation rules

Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MagyarorszagTajSzamError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `MagyarorszagTajSzamError.Length` | too few or too many characters once separators are removed | `123 456 78` |
| `MagyarorszagTajSzamError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `MagyarorszagTajSzam.Validate(string) : MagyarorszagTajSzamError?` | Check a value; on failure, name the rule it broke. |
| `MagyarorszagTajSzam.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `MagyarorszagTajSzam.Compact(string) : string` | The normalized form that is validated and stored. |
| `MagyarorszagTajSzam` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `MagyarorszagTajSzamError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `MagyarorszagTajSzam.Describe(MagyarorszagTajSzamError) : string` | A fixed description of each error kind. |
| `MagyarorszagTajSzamException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `magyarorszag-taj-szam` for every input.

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

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- [Specification](spec/index.md)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
