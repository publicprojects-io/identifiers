# PublicProjects.VietNamCanCuocCongDan

Validate the **Citizen Identification Number (CCCD)** of **Viet Nam** — Số căn cước công dân (CCCD) (Việt Nam) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`viet-nam-can-cuoc-cong-dan`](https://github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

**Where to find it:** Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

| | |
|---|---|
| Country | Viet Nam (Việt Nam), ISO 3166 code `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.VietNamCanCuocCongDan
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
VietNamCanCuocCongDan.Validate("001 0 80 123456"); // null
VietNamCanCuocCongDan.IsValid("001 0 80 123456"); // true

// A malformed value fails with the rule it broke.
VietNamCanCuocCongDan.Validate("\u00a701 0 80 123456"); // VietNamCanCuocCongDanError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "001 0 80 123456";
if (VietNamCanCuocCongDan.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(VietNamCanCuocCongDan.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(VietNamCanCuocCongDanError error) => error switch
{
        VietNamCanCuocCongDanError.Characters => "This number contains characters that are not allowed.",
        VietNamCanCuocCongDanError.Length => "This number has the wrong number of characters.",
        VietNamCanCuocCongDanError.Checksum => "This number looks mistyped: its check digit does not match.",
        VietNamCanCuocCongDanError.Date => "The date of birth in this number is not a real date.",
        VietNamCanCuocCongDanError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = VietNamCanCuocCongDan.Validate("\u00a701 0 80 123456");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(VietNamCanCuocCongDan id) => $"stored {id.Value.Length} characters";

var id = VietNamCanCuocCongDan.Parse("001 0 80 123456");
Assert.Equal("001080123456", id.Value);
Assert.Equal("stored 12 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("001080123456", VietNamCanCuocCongDan.Compact("001 0 80 123456"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["001 0 80 123456", "\u00a701 0 80 123456", ""];
var accepted = inputs.Where(VietNamCanCuocCongDan.IsValid).ToArray();
Assert.Equal(new[] { "001 0 80 123456" }, accepted);

var problems = inputs.Select(VietNamCanCuocCongDan.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<VietNamCanCuocCongDanException>(() => VietNamCanCuocCongDan.Parse("\u00a701 0 80 123456"));
Assert.Equal(VietNamCanCuocCongDanError.Characters, thrown.Error);
Assert.False(VietNamCanCuocCongDan.TryParse("\u00a701 0 80 123456", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001 0 80 123456` | `null` |
| `00108012345` | `VietNamCanCuocCongDanError.Length` |
| `§01 0 80 123456` | `VietNamCanCuocCongDanError.Characters` |

## Format

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Validation rules

Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `VietNamCanCuocCongDanError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01 0 80 123456` |
| `VietNamCanCuocCongDanError.Length` | too few or too many characters once separators are removed | `00108012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `VietNamCanCuocCongDan.Validate(string) : VietNamCanCuocCongDanError?` | Check a value; on failure, name the rule it broke. |
| `VietNamCanCuocCongDan.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `VietNamCanCuocCongDan.Compact(string) : string` | The normalized form that is validated and stored. |
| `VietNamCanCuocCongDan` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `VietNamCanCuocCongDanError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `VietNamCanCuocCongDan.Describe(VietNamCanCuocCongDanError) : string` | A fixed description of each error kind. |
| `VietNamCanCuocCongDanException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `viet-nam-can-cuoc-cong-dan` for every input.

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

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- [Specification](spec/index.md)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
