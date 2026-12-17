# PublicProjects.PolskaNumerIdentyfikacjiPodatkowej

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.PolskaNumerIdentyfikacjiPodatkowej
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
PolskaNumerIdentyfikacjiPodatkowej.Validate("123-456-32-18"); // null
PolskaNumerIdentyfikacjiPodatkowej.IsValid("123-456-32-18"); // true

// A malformed value fails with the rule it broke.
PolskaNumerIdentyfikacjiPodatkowej.Validate("\u00a723-456-32-18"); // PolskaNumerIdentyfikacjiPodatkowejError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "123-456-32-18";
if (PolskaNumerIdentyfikacjiPodatkowej.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(PolskaNumerIdentyfikacjiPodatkowej.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(PolskaNumerIdentyfikacjiPodatkowejError error) => error switch
{
        PolskaNumerIdentyfikacjiPodatkowejError.Characters => "This number contains characters that are not allowed.",
        PolskaNumerIdentyfikacjiPodatkowejError.Length => "This number has the wrong number of characters.",
        PolskaNumerIdentyfikacjiPodatkowejError.Checksum => "This number looks mistyped: its check digit does not match.",
        PolskaNumerIdentyfikacjiPodatkowejError.Date => "The date of birth in this number is not a real date.",
        PolskaNumerIdentyfikacjiPodatkowejError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = PolskaNumerIdentyfikacjiPodatkowej.Validate("\u00a723-456-32-18");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(PolskaNumerIdentyfikacjiPodatkowej id) => $"stored {id.Value.Length} characters";

var id = PolskaNumerIdentyfikacjiPodatkowej.Parse("123-456-32-18");
Assert.Equal("1234563218", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1234563218", PolskaNumerIdentyfikacjiPodatkowej.Compact("123-456-32-18"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["123-456-32-18", "\u00a723-456-32-18", ""];
var accepted = inputs.Where(PolskaNumerIdentyfikacjiPodatkowej.IsValid).ToArray();
Assert.Equal(new[] { "123-456-32-18" }, accepted);

var problems = inputs.Select(PolskaNumerIdentyfikacjiPodatkowej.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<PolskaNumerIdentyfikacjiPodatkowejException>(() => PolskaNumerIdentyfikacjiPodatkowej.Parse("\u00a723-456-32-18"));
Assert.Equal(PolskaNumerIdentyfikacjiPodatkowejError.Characters, thrown.Error);
Assert.False(PolskaNumerIdentyfikacjiPodatkowej.TryParse("\u00a723-456-32-18", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `null` |
| `526-025-02-74` | `null` |
| `526-025-02` | `PolskaNumerIdentyfikacjiPodatkowejError.Length` |
| `0234563218` | `PolskaNumerIdentyfikacjiPodatkowejError.Checksum` |
| `§23-456-32-18` | `PolskaNumerIdentyfikacjiPodatkowejError.Characters` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PolskaNumerIdentyfikacjiPodatkowejError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `PolskaNumerIdentyfikacjiPodatkowejError.Length` | too few or too many characters once separators are removed | `526-025-02` |
| `PolskaNumerIdentyfikacjiPodatkowejError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PolskaNumerIdentyfikacjiPodatkowej.Validate(string) : PolskaNumerIdentyfikacjiPodatkowejError?` | Check a value; on failure, name the rule it broke. |
| `PolskaNumerIdentyfikacjiPodatkowej.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `PolskaNumerIdentyfikacjiPodatkowej.Compact(string) : string` | The normalized form that is validated and stored. |
| `PolskaNumerIdentyfikacjiPodatkowej` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `PolskaNumerIdentyfikacjiPodatkowejError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `PolskaNumerIdentyfikacjiPodatkowej.Describe(PolskaNumerIdentyfikacjiPodatkowejError) : string` | A fixed description of each error kind. |
| `PolskaNumerIdentyfikacjiPodatkowejException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
