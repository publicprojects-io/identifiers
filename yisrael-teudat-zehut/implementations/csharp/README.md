# PublicProjects.YisraelTeudatZehut

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.YisraelTeudatZehut
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
YisraelTeudatZehut.Validate("000000018"); // null
YisraelTeudatZehut.IsValid("000000018"); // true

// A malformed value fails with the rule it broke.
YisraelTeudatZehut.Validate("\u00a700000018"); // YisraelTeudatZehutError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "000000018";
if (YisraelTeudatZehut.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(YisraelTeudatZehut.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(YisraelTeudatZehutError error) => error switch
{
        YisraelTeudatZehutError.Characters => "This number contains characters that are not allowed.",
        YisraelTeudatZehutError.Length => "This number has the wrong number of characters.",
        YisraelTeudatZehutError.Checksum => "This number looks mistyped: its check digit does not match.",
        YisraelTeudatZehutError.Date => "The date of birth in this number is not a real date.",
        YisraelTeudatZehutError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = YisraelTeudatZehut.Validate("\u00a700000018");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(YisraelTeudatZehut id) => $"stored {id.Value.Length} characters";

var id = YisraelTeudatZehut.Parse("000000018");
Assert.Equal("000000018", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("000000018", YisraelTeudatZehut.Compact("000000018"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["000000018", "\u00a700000018", ""];
var accepted = inputs.Where(YisraelTeudatZehut.IsValid).ToArray();
Assert.Equal(new[] { "000000018" }, accepted);

var problems = inputs.Select(YisraelTeudatZehut.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<YisraelTeudatZehutException>(() => YisraelTeudatZehut.Parse("\u00a700000018"));
Assert.Equal(YisraelTeudatZehutError.Characters, thrown.Error);
Assert.False(YisraelTeudatZehut.TryParse("\u00a700000018", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `000000018` | `null` |
| `123456782` | `null` |
| `123456783` | `YisraelTeudatZehutError.Checksum` |
| `18` | `YisraelTeudatZehutError.Length` |
| `12345678x` | `YisraelTeudatZehutError.Characters` |
| `000000019` | `YisraelTeudatZehutError.Checksum` |
| `§00000018` | `YisraelTeudatZehutError.Characters` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `YisraelTeudatZehutError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `YisraelTeudatZehutError.Length` | too few or too many characters once separators are removed | `18` |
| `YisraelTeudatZehutError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `YisraelTeudatZehut.Validate(string) : YisraelTeudatZehutError?` | Check a value; on failure, name the rule it broke. |
| `YisraelTeudatZehut.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `YisraelTeudatZehut.Compact(string) : string` | The normalized form that is validated and stored. |
| `YisraelTeudatZehut` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `YisraelTeudatZehutError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `YisraelTeudatZehut.Describe(YisraelTeudatZehutError) : string` | A fixed description of each error kind. |
| `YisraelTeudatZehutException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
