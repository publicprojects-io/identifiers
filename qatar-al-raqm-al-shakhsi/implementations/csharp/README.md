# PublicProjects.QatarAlRaqmAlShakhsi

Validate the **Qatar ID Number (QID)** of **Qatar** — الرقم الشخصي (al-Raqm al-Shakhṣī) (قطر (Qaṭar)) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Where to find it:** Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
dotnet add package PublicProjects.QatarAlRaqmAlShakhsi
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
QatarAlRaqmAlShakhsi.Validate("28563412345"); // null
QatarAlRaqmAlShakhsi.IsValid("28563412345"); // true

// A malformed value fails with the rule it broke.
QatarAlRaqmAlShakhsi.Validate("\u00a78563412345"); // QatarAlRaqmAlShakhsiError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "28563412345";
if (QatarAlRaqmAlShakhsi.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(QatarAlRaqmAlShakhsi.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(QatarAlRaqmAlShakhsiError error) => error switch
{
        QatarAlRaqmAlShakhsiError.Characters => "This number contains characters that are not allowed.",
        QatarAlRaqmAlShakhsiError.Length => "This number has the wrong number of characters.",
        QatarAlRaqmAlShakhsiError.Checksum => "This number looks mistyped: its check digit does not match.",
        QatarAlRaqmAlShakhsiError.Date => "The date of birth in this number is not a real date.",
        QatarAlRaqmAlShakhsiError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = QatarAlRaqmAlShakhsi.Validate("\u00a78563412345");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(QatarAlRaqmAlShakhsi id) => $"stored {id.Value.Length} characters";

var id = QatarAlRaqmAlShakhsi.Parse("28563412345");
Assert.Equal("28563412345", id.Value);
Assert.Equal("stored 11 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("28563412345", QatarAlRaqmAlShakhsi.Compact("28563412345"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["28563412345", "\u00a78563412345", ""];
var accepted = inputs.Where(QatarAlRaqmAlShakhsi.IsValid).ToArray();
Assert.Equal(new[] { "28563412345" }, accepted);

var problems = inputs.Select(QatarAlRaqmAlShakhsi.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<QatarAlRaqmAlShakhsiException>(() => QatarAlRaqmAlShakhsi.Parse("\u00a78563412345"));
Assert.Equal(QatarAlRaqmAlShakhsiError.Characters, thrown.Error);
Assert.False(QatarAlRaqmAlShakhsi.TryParse("\u00a78563412345", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `28563412345` | `null` |
| `2856341234` | `QatarAlRaqmAlShakhsiError.Length` |
| `18563412345` | `QatarAlRaqmAlShakhsiError.Structure` |
| `§8563412345` | `QatarAlRaqmAlShakhsiError.Characters` |

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Validation rules

Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `QatarAlRaqmAlShakhsiError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§8563412345` |
| `QatarAlRaqmAlShakhsiError.Length` | too few or too many characters once separators are removed | `2856341234` |
| `QatarAlRaqmAlShakhsiError.Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `18563412345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `QatarAlRaqmAlShakhsi.Validate(string) : QatarAlRaqmAlShakhsiError?` | Check a value; on failure, name the rule it broke. |
| `QatarAlRaqmAlShakhsi.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `QatarAlRaqmAlShakhsi.Compact(string) : string` | The normalized form that is validated and stored. |
| `QatarAlRaqmAlShakhsi` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `QatarAlRaqmAlShakhsiError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `QatarAlRaqmAlShakhsi.Describe(QatarAlRaqmAlShakhsiError) : string` | A fixed description of each error kind. |
| `QatarAlRaqmAlShakhsiException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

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
- **Same as Rust.** Results match the Rust crate `qatar-al-raqm-al-shakhsi` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
