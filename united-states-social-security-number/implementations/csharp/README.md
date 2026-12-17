# PublicProjects.UnitedStatesSocialSecurityNumber

Validate the **Social Security Number (SSN)** of **United States** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.UnitedStatesSocialSecurityNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
UnitedStatesSocialSecurityNumber.Validate("123-45-6789"); // null
UnitedStatesSocialSecurityNumber.IsValid("123-45-6789"); // true

// A malformed value fails with the rule it broke.
UnitedStatesSocialSecurityNumber.Validate("\u00a723-45-6789"); // UnitedStatesSocialSecurityNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "123-45-6789";
if (UnitedStatesSocialSecurityNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(UnitedStatesSocialSecurityNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(UnitedStatesSocialSecurityNumberError error) => error switch
{
        UnitedStatesSocialSecurityNumberError.Characters => "This number contains characters that are not allowed.",
        UnitedStatesSocialSecurityNumberError.Length => "This number has the wrong number of characters.",
        UnitedStatesSocialSecurityNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        UnitedStatesSocialSecurityNumberError.Date => "The date of birth in this number is not a real date.",
        UnitedStatesSocialSecurityNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = UnitedStatesSocialSecurityNumber.Validate("\u00a723-45-6789");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(UnitedStatesSocialSecurityNumber id) => $"stored {id.Value.Length} characters";

var id = UnitedStatesSocialSecurityNumber.Parse("123-45-6789");
Assert.Equal("123456789", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("123456789", UnitedStatesSocialSecurityNumber.Compact("123-45-6789"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["123-45-6789", "\u00a723-45-6789", ""];
var accepted = inputs.Where(UnitedStatesSocialSecurityNumber.IsValid).ToArray();
Assert.Equal(new[] { "123-45-6789" }, accepted);

var problems = inputs.Select(UnitedStatesSocialSecurityNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<UnitedStatesSocialSecurityNumberException>(() => UnitedStatesSocialSecurityNumber.Parse("\u00a723-45-6789"));
Assert.Equal(UnitedStatesSocialSecurityNumberError.Characters, thrown.Error);
Assert.False(UnitedStatesSocialSecurityNumber.TryParse("\u00a723-45-6789", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `null` |
| `899-99-9999` | `null` |
| `000-12-3456` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `666-12-3456` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `900-12-3456` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `123-00-6789` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `123-45-0000` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `123-45-678` | `UnitedStatesSocialSecurityNumberError.Length` |
| `123-45-678x` | `UnitedStatesSocialSecurityNumberError.Characters` |
| `000-45-6789` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `666-45-6789` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `900-45-6789` | `UnitedStatesSocialSecurityNumberError.Structure` |
| `§23-45-6789` | `UnitedStatesSocialSecurityNumberError.Characters` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UnitedStatesSocialSecurityNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `UnitedStatesSocialSecurityNumberError.Length` | too few or too many characters once separators are removed | `123-45-678` |
| `UnitedStatesSocialSecurityNumberError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `UnitedStatesSocialSecurityNumber.Validate(string) : UnitedStatesSocialSecurityNumberError?` | Check a value; on failure, name the rule it broke. |
| `UnitedStatesSocialSecurityNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `UnitedStatesSocialSecurityNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `UnitedStatesSocialSecurityNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `UnitedStatesSocialSecurityNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `UnitedStatesSocialSecurityNumber.Describe(UnitedStatesSocialSecurityNumberError) : string` | A fixed description of each error kind. |
| `UnitedStatesSocialSecurityNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
