# PublicProjects.NorgeFodselsnummer

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.NorgeFodselsnummer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
NorgeFodselsnummer.Validate("01010750160"); // null
NorgeFodselsnummer.IsValid("01010750160"); // true

// A malformed value fails with the rule it broke.
NorgeFodselsnummer.Validate("\u00a71010750160"); // NorgeFodselsnummerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "01010750160";
if (NorgeFodselsnummer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(NorgeFodselsnummer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(NorgeFodselsnummerError error) => error switch
{
        NorgeFodselsnummerError.Characters => "This number contains characters that are not allowed.",
        NorgeFodselsnummerError.Length => "This number has the wrong number of characters.",
        NorgeFodselsnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
        NorgeFodselsnummerError.Date => "The date of birth in this number is not a real date.",
        NorgeFodselsnummerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = NorgeFodselsnummer.Validate("\u00a71010750160");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(NorgeFodselsnummer id) => $"stored {id.Value.Length} characters";

var id = NorgeFodselsnummer.Parse("01010750160");
Assert.Equal("01010750160", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("01010750160", NorgeFodselsnummer.Compact("01010750160"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["01010750160", "\u00a71010750160", ""];
var accepted = inputs.Where(NorgeFodselsnummer.IsValid).ToArray();
Assert.Equal(new[] { "01010750160" }, accepted);

var problems = inputs.Select(NorgeFodselsnummer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<NorgeFodselsnummerException>(() => NorgeFodselsnummer.Parse("\u00a71010750160"));
Assert.Equal(NorgeFodselsnummerError.Characters, thrown.Error);
Assert.False(NorgeFodselsnummer.TryParse("\u00a71010750160", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `null` |
| `0101851000` | `NorgeFodselsnummerError.Length` |
| `0101851000x` | `NorgeFodselsnummerError.Characters` |
| `81010750160` | `NorgeFodselsnummerError.Date` |
| `11010750160` | `NorgeFodselsnummerError.Checksum` |
| `§1010750160` | `NorgeFodselsnummerError.Characters` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NorgeFodselsnummerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `NorgeFodselsnummerError.Length` | too few or too many characters once separators are removed | `0101851000` |
| `NorgeFodselsnummerError.Date` | the embedded date of birth is not a real calendar date | `81010750160` |
| `NorgeFodselsnummerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `NorgeFodselsnummer.Validate(string) : NorgeFodselsnummerError?` | Check a value; on failure, name the rule it broke. |
| `NorgeFodselsnummer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `NorgeFodselsnummer.Compact(string) : string` | The normalized form that is validated and stored. |
| `NorgeFodselsnummer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `NorgeFodselsnummerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `NorgeFodselsnummer.Describe(NorgeFodselsnummerError) : string` | A fixed description of each error kind. |
| `NorgeFodselsnummerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
