# PublicProjects.BharatAyushmanBharatHealthAccountNumber

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.BharatAyushmanBharatHealthAccountNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
BharatAyushmanBharatHealthAccountNumber.Validate("12-3456-7890-1234"); // null
BharatAyushmanBharatHealthAccountNumber.IsValid("12-3456-7890-1234"); // true

// A malformed value fails with the rule it broke.
BharatAyushmanBharatHealthAccountNumber.Validate("\u00a72-3456-7890-1234"); // BharatAyushmanBharatHealthAccountNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "12-3456-7890-1234";
if (BharatAyushmanBharatHealthAccountNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(BharatAyushmanBharatHealthAccountNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(BharatAyushmanBharatHealthAccountNumberError error) => error switch
{
        BharatAyushmanBharatHealthAccountNumberError.Characters => "This number contains characters that are not allowed.",
        BharatAyushmanBharatHealthAccountNumberError.Length => "This number has the wrong number of characters.",
        BharatAyushmanBharatHealthAccountNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        BharatAyushmanBharatHealthAccountNumberError.Date => "The date of birth in this number is not a real date.",
        BharatAyushmanBharatHealthAccountNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = BharatAyushmanBharatHealthAccountNumber.Validate("\u00a72-3456-7890-1234");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(BharatAyushmanBharatHealthAccountNumber id) => $"stored {id.Value.Length} characters";

var id = BharatAyushmanBharatHealthAccountNumber.Parse("12-3456-7890-1234");
Assert.Equal("12345678901234", id.Value);
Assert.Equal("stored 14 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("12345678901234", BharatAyushmanBharatHealthAccountNumber.Compact("12-3456-7890-1234"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["12-3456-7890-1234", "\u00a72-3456-7890-1234", ""];
var accepted = inputs.Where(BharatAyushmanBharatHealthAccountNumber.IsValid).ToArray();
Assert.Equal(new[] { "12-3456-7890-1234" }, accepted);

var problems = inputs.Select(BharatAyushmanBharatHealthAccountNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<BharatAyushmanBharatHealthAccountNumberException>(() => BharatAyushmanBharatHealthAccountNumber.Parse("\u00a72-3456-7890-1234"));
Assert.Equal(BharatAyushmanBharatHealthAccountNumberError.Characters, thrown.Error);
Assert.False(BharatAyushmanBharatHealthAccountNumber.TryParse("\u00a72-3456-7890-1234", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `null` |
| `1234567890123` | `BharatAyushmanBharatHealthAccountNumberError.Length` |
| `§2-3456-7890-1234` | `BharatAyushmanBharatHealthAccountNumberError.Characters` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BharatAyushmanBharatHealthAccountNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `BharatAyushmanBharatHealthAccountNumberError.Length` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BharatAyushmanBharatHealthAccountNumber.Validate(string) : BharatAyushmanBharatHealthAccountNumberError?` | Check a value; on failure, name the rule it broke. |
| `BharatAyushmanBharatHealthAccountNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `BharatAyushmanBharatHealthAccountNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `BharatAyushmanBharatHealthAccountNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `BharatAyushmanBharatHealthAccountNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `BharatAyushmanBharatHealthAccountNumber.Describe(BharatAyushmanBharatHealthAccountNumberError) : string` | A fixed description of each error kind. |
| `BharatAyushmanBharatHealthAccountNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
