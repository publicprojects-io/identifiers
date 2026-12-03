#!/usr/bin/env python3
"""Generate one self-contained C# (.NET) package per national identifier.

Each package is the C# twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/csharp/defs/*.cs (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/csharp/generate_csharp.py [slug-or-def-name ...]
Output: <crate>/<crate>-csharp/
"""

import re
import sys
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

TARGET = "net8.0"
TEST_SDK = "18.11.1"
XUNIT = "2.9.3"
XUNIT_RUNNER = "3.1.5"


def s(v):
    return lc.json_str(v)


def result(r):
    return "null" if r == "Ok" else f"{r}"


def indent(text, n):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def xml(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def summary(text, pad="    "):
    return f"{pad}/// <summary>\n{lc.wrap(xml(text), pad + '/// ')}\n{pad}/// </summary>"


def tutorial(c):
    ty, err, exc = c.ty, f"{c.ty}Error", f"{c.ty}Exception"
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    msgs = "\n".join(f"        {err}.{k} => {s(rs.USER_MESSAGES[k])}," for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""var typed = {ex};
if ({ty}.Validate(typed) is null)
{{
    // Accept the value.
}}
Assert.True({ty}.IsValid(typed));"""),
        ("2. Tell the user what is wrong", f"""static string Message({err} error) => error switch
{{
{msgs}
    _ => "This number is not valid.",
}};

var error = {ty}.Validate({bad});
Assert.Equal({s(rs.USER_MESSAGES["Characters"])}, error is {{ }} e ? Message(e) : "");"""),
        ("3. Keep the validated value", f"""static string Record({ty} id) => $"stored {{id.Value.Length}} characters";

var id = {ty}.Parse({ex});
Assert.Equal({cex}, id.Value);
Assert.Equal("stored {len(c.compact_example)} characters", Record(id));"""),
        ("4. Normalize before storing", f"""Assert.Equal({cex}, {ty}.Compact({ex}));"""),
        ("5. Check many values at once", f"""string[] inputs = [{ex}, {bad}, ""];
var accepted = inputs.Where({ty}.IsValid).ToArray();
Assert.Equal(new[] {{ {ex} }}, accepted);

var problems = inputs.Select({ty}.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);"""),
        ("6. Catch an invalid value", f"""var thrown = Assert.Throws<{exc}>(() => {ty}.Parse({bad}));
Assert.Equal({err}.Characters, thrown.Error);
Assert.False({ty}.TryParse({bad}, out _));"""),
    ]


def quick(c):
    ty, err = c.ty, f"{c.ty}Error"
    return f"""using PublicProjects;

// A well-formed value passes.
{ty}.Validate({s(c.example)}); // null
{ty}.IsValid({s(c.example)}); // true

// A malformed value fails with the rule it broke.
{ty}.Validate({s(c.bad)}); // {err}.Characters"""


def readme_snippet(body):
    """A tutorial body as shown in the README: with its using lines."""
    return "using PublicProjects;\nusing Xunit;\n\n" + body


def lang(c):
    ty, err, exc = c.ty, f"{c.ty}Error", f"{c.ty}Exception"
    pkg = f"PublicProjects.{ty}"
    return {
        "lang": "C#",
        "fence": "csharp",
        "title": pkg,
        "install": f"```sh\ndotnet add package {pkg}\n```",
        "requirement": f"The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.",
        "quick": quick(c),
        "tutorial": [(t, readme_snippet(b)) for t, b in tutorial(c)],
        "result": lambda r: "null" if r == "Ok" else f"{err}.{r}",
        "kind": lambda k: f"{err}.{k}",
        "api_rows": [
            [f"`{ty}.Validate(string) : {err}?`", "Check a value; on failure, name the rule it broke."],
            [f"`{ty}.IsValid(string?) : bool`", "Check a value when only yes or no matters."],
            [f"`{ty}.Compact(string) : string`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`."],
            [f"`{err}`", "`Characters`, `Length`, `Checksum`, `Date`, `Structure`."],
            [f"`{ty}.Describe({err}) : string`", "A fixed description of each error kind."],
            [f"`{exc}`", "Thrown by `Parse`; `Error` names the rule. Extends `FormatException`."],
        ] + ([[f"`{ty}.LuhnCheckPasses(string) : bool`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "LuhnCheckPasses",
        "null_note": "A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.",
        "design": [
            "**Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.",
        ],
        "development": "dotnet test     # unit tests, worked examples and the README examples\ndotnet pack -c Release",
        "doc_word": "XML documentation",
        "package_id": pkg,
        "source": f"src/{pkg}/{ty}.cs",
        "names": {
            "compact_sig": f"{ty}.Compact(string value) : string",
            "null_clause": "; throws `ArgumentNullException` only for null",
            "idempotent": "Compact(Compact(x)) == Compact(x)",
            "validate_sig": f"{ty}.Validate(string value) : {err}?",
            "valid_means": "`null`",
            "rust_map": f"`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `{err}.K`",
        },
        "contract": [
            f"`{ty}.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.",
            f"`{ty}.Parse(x)` throws `{exc}` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.",
            f"`{ty}.TryParse(x, out id)` returns false exactly when `Parse` would throw.",
            "`Value` and `ToString()` give the compact form; equality and hashing compare it.",
            "The constructor is private; `default` holds an empty string and was never validated.",
        ],
    }


def source(c, cdef, helpers, order):
    ty, err, exc = c.ty, f"{c.ty}Error", f"{c.ty}Exception"
    i = c.info
    code = cdef["code"]
    if not re.search(r"\bstring CompactUnchecked\(", code):
        code += "\n/// <summary>Separators removed; see <see cref=\"Compact\"/>.</summary>\nprivate static string CompactUnchecked(string value) => StripSeparators(value);\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    reach = "\n".join(
        f"{summary(lc.kind_doc(k, c.errors))}\n    {k},\n"
        for k in lc.KINDS)
    describe = "\n".join(f"        E.{k} => {s(t)}," for k, _, t in rs.ERRORS)
    errs = "\n".join(f"/// <item><description><c>{k}</c>: {xml(rs.ERROR_GUIDE[k])}.</description></item>" for k in c.errors)
    return f'''// {i['name_en']} — {i['country_en']}.
//
{lc.wrap(f"The C# twin of the Rust crate `{c.crate}`: same rules, same error kinds, same worked examples. The contract is in spec/index.md.", '// ')}

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.{err};

namespace PublicProjects;

/// <summary>
/// Why a {xml(i['name_en'])} ({xml(i['country_en'])}) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="{ty}.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum {err}
{{
{reach}}}

/// <summary>
/// The exception thrown by <see cref="{ty}.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class {exc} : FormatException
{{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public {exc}()
        : this(E.Characters)
    {{
    }}

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public {exc}(E error)
        : base({ty}.Describe(error))
    {{
        Error = error;
    }}

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public {exc}(string message)
        : base(message)
    {{
    }}

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public {exc}(string message, Exception innerException)
        : base(message, innerException)
    {{
    }}

    /// <summary>The rule that failed.</summary>
    public E Error {{ get; }}
}}

/// <summary>
{lc.wrap(xml(f"A {i['name_en']} ({i['country_en']}) that has passed Validate, held in its compact form, together with the static functions that validate one."), '/// ')}
/// </summary>
/// <remarks>
/// <para>
{lc.wrap(xml(i['description']), '/// ')}
/// </para>
/// <para>
{lc.wrap(xml(rs.md_doc(c.meta['doc'], 'LuhnCheckPasses')), '/// ')}
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out {ty})"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// {ty}.Validate({xml(s(c.example))}); // null
/// {ty}.Parse({xml(s(c.example))}).Value; // {xml(s(c.compact_example))}
/// </code>
/// </example>
public readonly struct {ty} : IEquatable<{ty}>, IParsable<{ty}>
{{
    private readonly string? _value;

    private {ty}(string value)
    {{
        _value = value;
    }}

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a {xml(i['name_en'])} ({xml(i['country_en'])}). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
{indent(errs, 4)}
    /// </list>
    /// </remarks>
    /// <param name="value">The identifier as typed or stored, with or without separators.</param>
    /// <returns>
    /// <c>null</c> when every rule passes, otherwise the first rule broken. A passing value is
    /// well formed; it is not proof that the identifier was issued.
    /// </returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static E? Validate(string value)
    {{
        ArgumentNullException.ThrowIfNull(value);
        // Separators are removed first, then the identifier's own rules run on what remains.
        return ValidateCompact(CompactUnchecked(value));
    }}

    /// <summary>True when <see cref="Validate"/> accepts the identifier.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool IsValid([NotNullWhen(true)] string? value) =>
        value is not null && Validate(value) is null;

    /// <summary>
{lc.wrap(xml(c.compact_rule), '    /// ')}
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="{ty}"/> stores its result. It
    /// never fails on a string: validation, not normalization, decides whether a value is
    /// acceptable. Applying it twice gives the same result as applying it once.
    /// </remarks>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The compact form.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static string Compact(string value)
    {{
        ArgumentNullException.ThrowIfNull(value);
        return CompactUnchecked(value);
    }}

    /// <summary>
    /// A short lower-case description of a rule, the same text as the Rust crate's
    /// <c>Display</c>. It never carries any part of the input.
    /// </summary>
    /// <param name="error">The rule.</param>
    /// <returns>The fixed description of the rule.</returns>
    public static string Describe(E error) => error switch
    {{
{describe}
        _ => throw new ArgumentOutOfRangeException(nameof(error)),
    }};

    /// <summary>Validates the identifier and keeps its <see cref="Compact"/> form.</summary>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The validated identifier.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    /// <exception cref="{exc}">
    /// The identifier breaks a rule; <see cref="{exc}.Error"/> names the first one.
    /// </exception>
    public static {ty} Parse(string value)
    {{
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is {{ }} error)
        {{
            throw new {exc}(error);
        }}
        return new {ty}(normalized);
    }}

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out {ty} result)
    {{
        if (value is not null)
        {{
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {{
                result = new {ty}(normalized);
                return true;
            }}
        }}
        result = default;
        return false;
    }}

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static {ty} IParsable<{ty}>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out {ty})"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<{ty}>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out {ty} result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals({ty} other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is {ty} other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==({ty} left, {ty} right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=({ty} left, {ty} right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

{indent(code.rstrip(), 4)}

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

{indent(helper_code.rstrip(), 4)}
}}
'''


def tests(c, cdef):
    ty, err, exc = c.ty, f"{c.ty}Error", f"{c.ty}Exception"
    worked = "\n".join(f"        {{ {s(v)}, {('null' if r == 'Ok' else 'E.' + r)} }}," for v, r in c.examples)
    extra = cdef["tests"]
    ex, bad = s(c.example), s(c.bad)
    return f'''using System;
using System.Linq;
using Xunit;
using E = PublicProjects.{err};
using Id = PublicProjects.{ty};

namespace PublicProjects.Tests;

public class {ty}Tests
{{
    /// <summary>Every worked example in spec/index.md, with its documented result.</summary>
    public static readonly TheoryData<string, E?> Worked = new()
    {{
{worked}
    }};

    /// <summary>The documented example is valid, and every constructor agrees with Validate.</summary>
    [Fact]
    public void ExampleIsValid()
    {{
        Assert.Null(Id.Validate({ex}));
        Assert.True(Id.IsValid({ex}));
        var id = Id.Parse({ex});
        Assert.Equal(Id.Compact({ex}), id.Value);
        Assert.Equal({s(c.compact_example)}, id.Value);
        Assert.Equal(id.Value, id.ToString());
        Assert.True(Id.TryParse({ex}, out var parsed));
        Assert.Equal(id, parsed);
        Assert.True(id == parsed);
        Assert.Equal(id.GetHashCode(), parsed.GetHashCode());
    }}

    /// <summary>Every worked example in the spec gives the documented result.</summary>
    [Theory]
    [MemberData(nameof(Worked))]
    public void WorkedExamples(string value, E? expected)
    {{
        Assert.Equal(expected, Id.Validate(value));
        Assert.Equal(expected is null, Id.IsValid(value));
        if (expected is {{ }} error)
        {{
            var thrown = Assert.Throws<{exc}>(() => Id.Parse(value));
            Assert.Equal(error, thrown.Error);
            Assert.False(Id.TryParse(value, out _));
        }}
        else
        {{
            Assert.Equal(Id.Compact(value), Id.Parse(value).Value);
        }}
    }}

    /// <summary>Compact is idempotent, and validating a value or its compact form agrees.</summary>
    [Theory]
    [MemberData(nameof(Worked))]
    public void CompactIsIdempotent(string value, E? expected)
    {{
        var once = Id.Compact(value);
        Assert.Equal(once, Id.Compact(once));
        Assert.Equal(expected, Id.Validate(once));
    }}

    /// <summary>Validation is total: no string throws, and null is rejected clearly.</summary>
    [Fact]
    public void NeverThrows()
    {{
        var example = {ex};
        var chars = example.EnumerateRunes().Select(r => r.ToString()).ToArray();
        for (var i = 0; i < chars.Length; i++)
        {{
            foreach (var replacement in new[] {{ "\\u00e9", "\\u20ac", "\\ud835\\udfd8", "\\u0000", "a", "Z", "-", " " }})
            {{
                var copy = (string[])chars.Clone();
                copy[i] = replacement;
                var value = string.Concat(copy);
                _ = Id.Validate(value);
                _ = Id.Compact(value);
            }}
        }}
        for (var i = 0; i + 1 < chars.Length; i++)
        {{
            foreach (var replacement in new[] {{ "\\u00e9", "\\u00df", "\\u00d1", "\\ud835\\udfd8" }})
            {{
                var value = string.Concat(chars[..i]) + replacement + string.Concat(chars[(i + 2)..]);
                _ = Id.Validate(value);
            }}
        }}
        for (var n = 0; n < 40; n++)
        {{
            foreach (var c in new[] {{ "0", "9", "A", "\\u00e9", "\\u20ac", "\\u00a7" }})
            {{
                _ = Id.Validate(string.Concat(Enumerable.Repeat(c, n)));
            }}
        }}
        Assert.Throws<ArgumentNullException>(() => Id.Validate(null!));
        Assert.Throws<ArgumentNullException>(() => Id.Compact(null!));
        Assert.Throws<ArgumentNullException>(() => Id.Parse(null!));
        Assert.False(Id.IsValid(null));
        Assert.False(Id.TryParse(null, out _));
    }}

    /// <summary>Errors name the rule and never echo the input.</summary>
    [Fact]
    public void ErrorsDoNotEchoInput()
    {{
        Assert.Equal(E.Characters, Id.Validate({bad}));
        var thrown = Assert.Throws<{exc}>(() => Id.Parse({bad}));
        Assert.Equal(E.Characters, thrown.Error);
        Assert.Equal(Id.Describe(E.Characters), thrown.Message);
        Assert.DoesNotContain("\\u00a7", thrown.Message, StringComparison.Ordinal);
        Assert.Equal("the check digit or check letter does not match", Id.Describe(E.Checksum));
        Assert.Equal(new[] {{ E.Characters, E.Length, E.Checksum, E.Date, E.Structure }}, Enum.GetValues<E>());
    }}
{"" if not extra else chr(10) + "    // Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + indent(extra, 4) + chr(10)}}}
'''


def readme_tests(c):
    ty = c.ty
    blocks = []
    for n, (title, body) in enumerate(tutorial(c), 1):
        blocks.append(f"    /// <summary>README: {xml(title)}</summary>\n    [Fact]\n    public void Tutorial{n}()\n    {{\n{indent(body, 8)}\n    }}")
    return f'''// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class {ty}ReadmeTests
{{
{(chr(10) + chr(10)).join(blocks)}
}}
'''


def csproj(c):
    i = c.info
    pkg = f"PublicProjects.{c.ty}"
    repo = lc.REPOSITORY.format(name=c.pkg)
    return f'''<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <TargetFramework>{TARGET}</TargetFramework>
    <LangVersion>latest</LangVersion>
    <Nullable>enable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <AnalysisLevel>latest-recommended</AnalysisLevel>
    <EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>
    <GenerateDocumentationFile>true</GenerateDocumentationFile>
    <Deterministic>true</Deterministic>
    <IsTrimmable>true</IsTrimmable>
    <IsAotCompatible>true</IsAotCompatible>
    <RootNamespace>PublicProjects</RootNamespace>

    <PackageId>{pkg}</PackageId>
    <Version>{rs.VERSION}</Version>
    <Authors>{lc.AUTHOR}</Authors>
    <Description>{xml(f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published.")}</Description>
    <PackageTags>national-identifier;identity;validation;checksum;{i['iso'].lower()}</PackageTags>
    <PackageLicenseExpression>{rs.LICENSE}</PackageLicenseExpression>
    <PackageReadmeFile>README.md</PackageReadmeFile>
    <RepositoryUrl>{repo}</RepositoryUrl>
    <RepositoryType>git</RepositoryType>
    <PackageProjectUrl>{repo}</PackageProjectUrl>
  </PropertyGroup>

  <ItemGroup>
    <None Include="../../README.md" Pack="true" PackagePath="/" />
    <None Include="../../LICENSE.md" Pack="true" PackagePath="/" />
    <None Include="../../spec/index.md" Pack="true" PackagePath="/spec/" />
  </ItemGroup>

</Project>
'''


def test_csproj(c):
    pkg = f"PublicProjects.{c.ty}"
    return f'''<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <TargetFramework>{TARGET}</TargetFramework>
    <RollForward>Major</RollForward>
    <LangVersion>latest</LangVersion>
    <Nullable>enable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <IsPackable>false</IsPackable>
    <IsTestProject>true</IsTestProject>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="{TEST_SDK}" />
    <PackageReference Include="xunit" Version="{XUNIT}" />
    <PackageReference Include="xunit.runner.visualstudio" Version="{XUNIT_RUNNER}" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="../../src/{pkg}/{pkg}.csproj" />
  </ItemGroup>

</Project>
'''


def sln(c):
    pkg = f"PublicProjects.{c.ty}"
    base = lc.REPOSITORY.format(name=c.pkg)
    sln_guid = str(uuid.uuid5(uuid.NAMESPACE_URL, f"{base}/sln")).upper()
    src_guid = str(uuid.uuid5(uuid.NAMESPACE_URL, f"{base}/src")).upper()
    test_guid = str(uuid.uuid5(uuid.NAMESPACE_URL, f"{base}/tests")).upper()
    csharp_type = "FAE04EC0-301F-11D3-BF4B-00C04F79EFBC"
    return (
        "\nMicrosoft Visual Studio Solution File, Format Version 12.00\n"
        "# Visual Studio Version 17\n"
        "VisualStudioVersion = 17.0.31903.59\n"
        "MinimumVisualStudioVersion = 10.0.40219.1\n"
        f'Project("{{{csharp_type}}}") = "{pkg}", "src\\{pkg}\\{pkg}.csproj", "{{{src_guid}}}"\n'
        "EndProject\n"
        f'Project("{{{csharp_type}}}") = "{pkg}.Tests", "tests\\{pkg}.Tests\\{pkg}.Tests.csproj", "{{{test_guid}}}"\n'
        "EndProject\n"
        "Global\n"
        "\tGlobalSection(SolutionConfigurationPlatforms) = preSolution\n"
        "\t\tDebug|Any CPU = Debug|Any CPU\n"
        "\t\tRelease|Any CPU = Release|Any CPU\n"
        "\tEndGlobalSection\n"
        "\tGlobalSection(ProjectConfigurationPlatforms) = postSolution\n"
        f"\t\t{{{src_guid}}}.Debug|Any CPU.ActiveCfg = Debug|Any CPU\n"
        f"\t\t{{{src_guid}}}.Debug|Any CPU.Build.0 = Debug|Any CPU\n"
        f"\t\t{{{src_guid}}}.Release|Any CPU.ActiveCfg = Release|Any CPU\n"
        f"\t\t{{{src_guid}}}.Release|Any CPU.Build.0 = Release|Any CPU\n"
        f"\t\t{{{test_guid}}}.Debug|Any CPU.ActiveCfg = Debug|Any CPU\n"
        f"\t\t{{{test_guid}}}.Debug|Any CPU.Build.0 = Debug|Any CPU\n"
        f"\t\t{{{test_guid}}}.Release|Any CPU.ActiveCfg = Release|Any CPU\n"
        f"\t\t{{{test_guid}}}.Release|Any CPU.Build.0 = Release|Any CPU\n"
        "\tEndGlobalSection\n"
        "\tGlobalSection(SolutionProperties) = preSolution\n"
        "\t\tHideSolutionNode = FALSE\n"
        "\tEndGlobalSection\n"
        "\tGlobalSection(ExtensibilityGlobals) = postSolution\n"
        f"\t\tSolutionGuid = {{{sln_guid}}}\n"
        "\tEndGlobalSection\n"
        "EndGlobal\n"
    )


def main():
    defs = lc.load_sections(HERE / "defs", "cs")
    helpers, order = lc.load_helpers(HERE / "helpers.cs")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-csharp"
        pkg = f"PublicProjects.{c.ty}"
        out = lc.package_dir(c.crate, "csharp")
        L = lang(c)
        (out / f"{pkg}.slnx").unlink(missing_ok=True)
        lc.write(out / f"{pkg}.sln", sln(c))
        lc.write(out / "src" / pkg / f"{pkg}.csproj", csproj(c))
        lc.write(out / "src" / pkg / f"{c.ty}.cs", source(c, defs[name], helpers, order))
        lc.write(out / "tests" / f"{pkg}.Tests" / f"{pkg}.Tests.csproj", test_csproj(c))
        lc.write(out / "tests" / f"{pkg}.Tests" / f"{c.ty}Tests.cs", tests(c, defs[name]))
        lc.write(out / "tests" / f"{pkg}.Tests" / f"{c.ty}ReadmeTests.cs", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", "bin/\nobj/\nTestResults/\n*.nupkg\n*.snupkg\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("csharp"))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} C# packages")


if __name__ == "__main__":
    main()
