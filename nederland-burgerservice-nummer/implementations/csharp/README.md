# PublicProjects.NederlandBurgerserviceNummer

Validate the **Citizen Service Number (BSN)** of **Netherlands** — Burgerservicenummer (BSN) (Nederland) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`nederland-burgerservice-nummer`](https://github.com/publicprojects-io/nederland-burgerservice-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

**Where to find it:** Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.NederlandBurgerserviceNummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
NederlandBurgerserviceNummer.Validate("111222333"); // null
NederlandBurgerserviceNummer.IsValid("111222333"); // true

// A malformed value fails with the rule it broke.
NederlandBurgerserviceNummer.Validate("\u00a711222333"); // NederlandBurgerserviceNummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "111222333";
if (NederlandBurgerserviceNummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(NederlandBurgerserviceNummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(NederlandBurgerserviceNummerError error) => error switch
{
        NederlandBurgerserviceNummerError.Characters => "This number contains characters that are not allowed.",
        NederlandBurgerserviceNummerError.Length => "This number has the wrong number of characters.",
        NederlandBurgerserviceNummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        NederlandBurgerserviceNummerError.Date => "The date of birth in this number is not a real date.",
        NederlandBurgerserviceNummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = NederlandBurgerserviceNummer.Validate("\u00a711222333");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(NederlandBurgerserviceNummer id) => $"stored {id.Value.Length} characters";

var id = NederlandBurgerserviceNummer.Parse("111222333");
Assert.Equal("111222333", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("111222333", NederlandBurgerserviceNummer.Compact("111222333"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["111222333", "\u00a711222333", ""];
var accepted = inputs.Where(NederlandBurgerserviceNummer.IsValid).ToArray();
Assert.Equal(new[] { "111222333" }, accepted);

var problems = inputs.Select(NederlandBurgerserviceNummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<NederlandBurgerserviceNummerException>(() => NederlandBurgerserviceNummer.Parse("\u00a711222333"));
Assert.Equal(NederlandBurgerserviceNummerError.Characters, thrown.Error);
Assert.False(NederlandBurgerserviceNummer.TryParse("\u00a711222333", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `111222333` | `null` |
| `111222334` | `NederlandBurgerserviceNummerError.Checksum` |
| `000000000` | `NederlandBurgerserviceNummerError.Checksum` |
| `11122233` | `NederlandBurgerserviceNummerError.Length` |
| `11122233a` | `NederlandBurgerserviceNummerError.Characters` |
| `§11222333` | `NederlandBurgerserviceNummerError.Characters` |

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Validation rules

Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NederlandBurgerserviceNummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `11122233a` |
| `NederlandBurgerserviceNummerError.Length` | too few or too many characters once separators are removed | `11122233` |
| `NederlandBurgerserviceNummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `111222334` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NederlandBurgerserviceNummer.Validate(string) : NederlandBurgerserviceNummerError?` | Check a value; on failure, name the rule it broke. |
| `NederlandBurgerserviceNummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `NederlandBurgerserviceNummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `NederlandBurgerserviceNummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `NederlandBurgerserviceNummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `NederlandBurgerserviceNummer.Describe(NederlandBurgerserviceNummerError) : string` | A fixed description of each error kind. |
| `NederlandBurgerserviceNummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `nederland-burgerservice-nummer` for every input.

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

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- [Specification](spec/index.md)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
