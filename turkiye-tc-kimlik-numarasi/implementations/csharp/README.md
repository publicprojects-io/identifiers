# PublicProjects.TurkiyeTcKimlikNumarasi

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.TurkiyeTcKimlikNumarasi
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
TurkiyeTcKimlikNumarasi.Validate("10000000146"); // null
TurkiyeTcKimlikNumarasi.IsValid("10000000146"); // true

// A malformed value fails with the rule it broke.
TurkiyeTcKimlikNumarasi.Validate("\u00a70000000146"); // TurkiyeTcKimlikNumarasiError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "10000000146";
if (TurkiyeTcKimlikNumarasi.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(TurkiyeTcKimlikNumarasi.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(TurkiyeTcKimlikNumarasiError error) => error switch
{
        TurkiyeTcKimlikNumarasiError.Characters => "This number contains characters that are not allowed.",
        TurkiyeTcKimlikNumarasiError.Length => "This number has the wrong number of characters.",
        TurkiyeTcKimlikNumarasiError.Checksum => "This number looks mistyped: its check digit does not match.",
        TurkiyeTcKimlikNumarasiError.Date => "The date of birth in this number is not a real date.",
        TurkiyeTcKimlikNumarasiError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = TurkiyeTcKimlikNumarasi.Validate("\u00a70000000146");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(TurkiyeTcKimlikNumarasi id) => $"stored {id.Value.Length} characters";

var id = TurkiyeTcKimlikNumarasi.Parse("10000000146");
Assert.Equal("10000000146", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("10000000146", TurkiyeTcKimlikNumarasi.Compact("10000000146"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["10000000146", "\u00a70000000146", ""];
var accepted = inputs.Where(TurkiyeTcKimlikNumarasi.IsValid).ToArray();
Assert.Equal(new[] { "10000000146" }, accepted);

var problems = inputs.Select(TurkiyeTcKimlikNumarasi.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<TurkiyeTcKimlikNumarasiException>(() => TurkiyeTcKimlikNumarasi.Parse("\u00a70000000146"));
Assert.Equal(TurkiyeTcKimlikNumarasiError.Characters, thrown.Error);
Assert.False(TurkiyeTcKimlikNumarasi.TryParse("\u00a70000000146", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `null` |
| `1234567890` | `TurkiyeTcKimlikNumarasiError.Length` |
| `1234567890x` | `TurkiyeTcKimlikNumarasiError.Characters` |
| `00000000146` | `TurkiyeTcKimlikNumarasiError.Structure` |
| `20000000146` | `TurkiyeTcKimlikNumarasiError.Checksum` |
| `§0000000146` | `TurkiyeTcKimlikNumarasiError.Characters` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `TurkiyeTcKimlikNumarasiError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `TurkiyeTcKimlikNumarasiError.Length` | too few or too many characters once separators are removed | `1234567890` |
| `TurkiyeTcKimlikNumarasiError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `TurkiyeTcKimlikNumarasiError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `TurkiyeTcKimlikNumarasi.Validate(string) : TurkiyeTcKimlikNumarasiError?` | Check a value; on failure, name the rule it broke. |
| `TurkiyeTcKimlikNumarasi.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `TurkiyeTcKimlikNumarasi.Compact(string) : string` | The normalized form that is validated and stored. |
| `TurkiyeTcKimlikNumarasi` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `TurkiyeTcKimlikNumarasiError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `TurkiyeTcKimlikNumarasi.Describe(TurkiyeTcKimlikNumarasiError) : string` | A fixed description of each error kind. |
| `TurkiyeTcKimlikNumarasiException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
