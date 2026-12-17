# PublicProjects.PrathetThaiLekPrajamTuaPrachachon

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.PrathetThaiLekPrajamTuaPrachachon
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
PrathetThaiLekPrajamTuaPrachachon.Validate("1-1017-00203-51-4"); // null
PrathetThaiLekPrajamTuaPrachachon.IsValid("1-1017-00203-51-4"); // true

// A malformed value fails with the rule it broke.
PrathetThaiLekPrajamTuaPrachachon.Validate("\u00a7-1017-00203-51-4"); // PrathetThaiLekPrajamTuaPrachachonError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "1-1017-00203-51-4";
if (PrathetThaiLekPrajamTuaPrachachon.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(PrathetThaiLekPrajamTuaPrachachon.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(PrathetThaiLekPrajamTuaPrachachonError error) => error switch
{
        PrathetThaiLekPrajamTuaPrachachonError.Characters => "This number contains characters that are not allowed.",
        PrathetThaiLekPrajamTuaPrachachonError.Length => "This number has the wrong number of characters.",
        PrathetThaiLekPrajamTuaPrachachonError.Checksum => "This number looks mistyped: its check digit does not match.",
        PrathetThaiLekPrajamTuaPrachachonError.Date => "The date of birth in this number is not a real date.",
        PrathetThaiLekPrajamTuaPrachachonError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = PrathetThaiLekPrajamTuaPrachachon.Validate("\u00a7-1017-00203-51-4");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(PrathetThaiLekPrajamTuaPrachachon id) => $"stored {id.Value.Length} characters";

var id = PrathetThaiLekPrajamTuaPrachachon.Parse("1-1017-00203-51-4");
Assert.Equal("1101700203514", id.Value);
Assert.Equal("stored 13 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("1101700203514", PrathetThaiLekPrajamTuaPrachachon.Compact("1-1017-00203-51-4"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["1-1017-00203-51-4", "\u00a7-1017-00203-51-4", ""];
var accepted = inputs.Where(PrathetThaiLekPrajamTuaPrachachon.IsValid).ToArray();
Assert.Equal(new[] { "1-1017-00203-51-4" }, accepted);

var problems = inputs.Select(PrathetThaiLekPrajamTuaPrachachon.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<PrathetThaiLekPrajamTuaPrachachonException>(() => PrathetThaiLekPrajamTuaPrachachon.Parse("\u00a7-1017-00203-51-4"));
Assert.Equal(PrathetThaiLekPrajamTuaPrachachonError.Characters, thrown.Error);
Assert.False(PrathetThaiLekPrajamTuaPrachachon.TryParse("\u00a7-1017-00203-51-4", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `null` |
| `1-1017-00207-03-0` | `null` |
| `1-1017-00207-03` | `PrathetThaiLekPrajamTuaPrachachonError.Length` |
| `0101700203514` | `PrathetThaiLekPrajamTuaPrachachonError.Checksum` |
| `§-1017-00203-51-4` | `PrathetThaiLekPrajamTuaPrachachonError.Characters` |

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Validation rules

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PrathetThaiLekPrajamTuaPrachachonError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-1017-00203-51-4` |
| `PrathetThaiLekPrajamTuaPrachachonError.Length` | too few or too many characters once separators are removed | `1-1017-00207-03` |
| `PrathetThaiLekPrajamTuaPrachachonError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101700203514` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PrathetThaiLekPrajamTuaPrachachon.Validate(string) : PrathetThaiLekPrajamTuaPrachachonError?` | Check a value; on failure, name the rule it broke. |
| `PrathetThaiLekPrajamTuaPrachachon.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `PrathetThaiLekPrajamTuaPrachachon.Compact(string) : string` | The normalized form that is validated and stored. |
| `PrathetThaiLekPrajamTuaPrachachon` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `PrathetThaiLekPrajamTuaPrachachonError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `PrathetThaiLekPrajamTuaPrachachon.Describe(PrathetThaiLekPrajamTuaPrachachonError) : string` | A fixed description of each error kind. |
| `PrathetThaiLekPrajamTuaPrachachonException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `prathet-thai-lek-prajam-tua-prachachon` for every input.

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

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- [Specification](spec/index.md)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
