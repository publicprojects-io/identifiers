#!/usr/bin/env python3
"""Generate one self-contained Kotlin (Maven) package per national identifier.

Each package is the Kotlin twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/kotlin/defs/*.kt (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/kotlin/generate_kotlin.py [slug-or-def-name ...]
Output: <crate>/<crate>-kotlin/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

GROUP = "io.publicprojects"
KOTLIN = "2.2.20"
JVM_TARGET = "17"
COMPILER_PLUGIN = "3.13.0"
SUREFIRE_PLUGIN = "3.2.5"
JAR_PLUGIN = "3.4.1"
RESOURCES_PLUGIN = "3.3.1"


def s(v):
    """A Kotlin string literal: JSON-style escaping, `$` escaped, non-ASCII as \\u escapes."""
    return lc.json_str(v).replace("$", "\\$")


def upper(kind):
    return kind.upper()


def indent(text, n):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def kdoc_text(text):
    return text.replace("*/", "*&#47;").replace("/*", "&#47;*")


def kdoc(text, pad=""):
    return f"{pad}/**\n{lc.wrap(kdoc_text(text), pad + ' * ')}\n{pad} */"


def package(c):
    return f"{GROUP}.{c.lib}"


def result(r):
    return "null" if r == "Ok" else f"ErrorKind.{upper(r)}"


def tutorial(c):
    ty = c.ty
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    msgs = "\n".join(f"    ErrorKind.{upper(k)} -> {s(rs.USER_MESSAGES[k])}" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""val typed = {ex}
if ({ty}.validate(typed) == null) {{
    // Accept the value.
}}
assertTrue({ty}.isValid(typed))"""),
        ("2. Tell the user what is wrong", f"""fun message(error: ErrorKind): String = when (error) {{
{msgs}
}}

val error = {ty}.validate({bad})
assertEquals({s(rs.USER_MESSAGES["Characters"])}, error?.let {{ message(it) }})"""),
        ("3. Keep the validated value", f"""val id = {ty}.parse({ex})
assertEquals({cex}, id.value)
assertEquals("stored {len(c.compact_example)} characters", "stored ${{id.value.length}} characters")"""),
        ("4. Normalize before storing", f"""assertEquals({cex}, {ty}.compact({ex}))"""),
        ("5. Check many values at once", f"""val inputs = listOf({ex}, {bad}, "")
val accepted = inputs.filter {{ {ty}.isValid(it) }}
assertEquals(listOf({ex}), accepted)

val problems = inputs.mapNotNull {{ {ty}.validate(it) }}
assertEquals(2, problems.size)"""),
        ("6. Catch an invalid value", f"""val thrown = assertFailsWith<IdentifierException> {{ {ty}.parse({bad}) }}
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull({ty}.parseOrNull({bad}))"""),
    ]


def readme_snippet(c, body):
    return (f"import {package(c)}.{c.ty}\nimport {package(c)}.ErrorKind\nimport {package(c)}.IdentifierException\n"
            "import kotlin.test.*\n\n" + body)


def lang(c):
    ty = c.ty
    art = c.pkg
    return {
        "lang": "Kotlin",
        "fence": "kotlin",
        "title": art,
        "install": f"""Gradle (Kotlin DSL):

```kotlin
implementation("{GROUP}:{art}:{rs.VERSION}")
```

Maven:

```xml
<dependency>
  <groupId>{GROUP}</groupId>
  <artifactId>{art}</artifactId>
  <version>{rs.VERSION}</version>
</dependency>
```""",
        "requirement": f"The package targets the JVM, Java {JVM_TARGET} or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `{package(c)}`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.",
        "quick": f"""import {package(c)}.{ty}

// A well-formed value passes.
{ty}.validate({s(c.example)}) // null
{ty}.isValid({s(c.example)}) // true

// A malformed value fails with the rule it broke.
{ty}.validate({s(c.bad)}) // ErrorKind.CHARACTERS""",
        "tutorial": [(t, readme_snippet(c, b)) for t, b in tutorial(c)],
        "result": result,
        "kind": lambda k: f"ErrorKind.{upper(k)}",
        "api_rows": [
            [f"`{ty}.validate(value: String): ErrorKind?`", "Check a value; on failure, name the rule it broke (`null` means valid)."],
            [f"`{ty}.isValid(value: String): Boolean`", "Check a value when only yes or no matters."],
            [f"`{ty}.compact(value: String): String`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`."],
            ["`ErrorKind`", "`CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description."],
            ["`IdentifierException`", "Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`."],
        ] + ([[f"`{ty}.luhnCheckPasses(value: String): Boolean`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "luhnCheckPasses",
        "null_note": "Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.",
        "design": [
            f"**Strict.** Compiled with all warnings as errors; `{ty}` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).",
        ],
        "development": "mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests",
        "doc_word": "KDoc",
        "package_id": f"{GROUP}:{art}",
        "source": f"src/main/kotlin/{package(c).replace('.', '/')}/{ty}.kt",
        "names": {
            "compact_sig": f"{ty}.compact(value: String): String",
            "null_clause": "",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": f"{ty}.validate(value: String): ErrorKind?",
            "valid_means": "`null`",
            "rust_map": "`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ErrorKind.K`",
        },
        "contract": [
            f"`{ty}.isValid(x)` is true exactly when `validate(x)` is `null`.",
            f"`{ty}.parse(x)` throws `IdentifierException` with `kind == e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.",
            f"`{ty}.parseOrNull(x)` is `null` exactly when `parse` would throw.",
            "`value` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.",
            "The constructor is private.",
        ],
    }


def error_kind(c):
    rows = []
    for k, _, t in rs.ERRORS:
        rows.append(f"{kdoc(lc.kind_doc(k, c.errors), '    ')}\n    {upper(k)}({s(t)}),")
    body = "\n\n".join(rows).rstrip(",") + ";"
    return f'''package {package(c)}

/**
 * Why a {kdoc_text(c.info['name_en'])} ({kdoc_text(c.info['country_en'])}) failed validation:
 * which rule it broke.
 *
 * [{c.ty}.validate] reports the first rule broken. The constants are the same in every
 * identifier package of this family, and match the Rust crates' `Error` variants. A constant
 * carries no part of the rejected input, so it is safe to log.
 *
 * @property description A short lower-case description of the rule, the same text as the Rust
 *     crate's `Display`. It never carries any part of the input.
 */
enum class ErrorKind(val description: String) {{
{body}
}}
'''


def exception(c):
    return f'''package {package(c)}

/**
 * Thrown by [{c.ty}.parse] for a value that [{c.ty}.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
'''


def source(c, kdef, helpers, order):
    ty = c.ty
    i = c.info
    code = kdef["code"]
    if not re.search(r"\bfun compactUnchecked\(", code):
        code += "\n/** Separators removed; see [compact]. */\nprivate fun compactUnchecked(value: String): String = stripSeparators(value)\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(lc.wrap(f"- [ErrorKind.{upper(k)}]: {kdoc_text(rs.ERROR_GUIDE[k])}.", "         * ").replace("\n         * ", "\n         *   ")
                     for k in c.errors)
    ex, cex = s(c.example), s(c.compact_example)
    return f'''package {package(c)}

/**
{lc.wrap(kdoc_text(f"A {i['name_en']} ({i['country_en']}) that has passed validate, held in its compact form; its companion object holds the functions that validate one."), ' * ')}
 *
{lc.wrap(kdoc_text(i['description']), ' * ')}
 *
{lc.wrap(kdoc_text(rs.md_doc(c.meta['doc'], 'luhnCheckPasses')), ' * ')}
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
{lc.wrap(f"This package is the Kotlin twin of the Rust crate `{c.crate}`: same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.", " * ")}
 *
 * ```kotlin
 * {ty}.validate({ex}) // null
 * {ty}.parse({ex}).value // {cex}
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class {ty} private constructor(val value: String) : Comparable<{ty}> {{
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is {ty} && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: {ty}): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {{
        /**
         * Validates a {kdoc_text(i['name_en'])} ({kdoc_text(i['country_en'])}). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
{errs}
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
{lc.wrap(kdoc_text(c.compact_rule), '         * ')}
         *
{lc.wrap(f"[validate] calls this first, and [{ty}] stores its result. It never fails on a string: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once.", "         * ")}
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): {ty} {{
            validate(value)?.let {{ throw IdentifierException(it) }}
            return {ty}(compactUnchecked(value))
        }}

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): {ty}? = if (isValid(value)) {ty}(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

{indent(code.rstrip(), 8)}
    }}
}}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

{helper_code.rstrip()}
'''


def public_extras(code):
    """Names of the public functions a def adds to the companion (such as luhnCheckPasses)."""
    return re.findall(r"^@JvmStatic\s*\n\s*fun (\w+)\(", code, flags=re.M)


def tests(c, kdef):
    ty = c.ty
    worked = ",\n".join(f"            {s(v)} to {result(r)}" for v, r in c.examples)
    extra = kdef["tests"]
    ex, bad = s(c.example), s(c.bad)
    names = ["compact", "isValid", "parse", "parseOrNull", "validate"] + public_extras(kdef["code"])
    imports = "\n".join(f"import {package(c)}.{ty}.Companion.{n}" for n in sorted(set(names)))
    return f'''package {package(c)}

{imports}
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class {ty}Test {{
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
{worked},
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {{
        assertEquals(expected, validate(value), value)
    }}

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {{
        expect({ex}, null)
        assertTrue(isValid({ex}))
        val id = parse({ex})
        assertEquals(compact({ex}), id.value)
        assertEquals({s(c.compact_example)}, id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull({ex}))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull({ex})).hashCode())
        assertEquals(0, id.compareTo(parse({ex})))
    }}

    @Test
    fun workedExamples() {{
        for ((value, expected) in worked) {{
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {{
                assertEquals(compact(value), parse(value).value, value)
            }} else {{
                val thrown = assertFailsWith<IdentifierException>(value) {{ parse(value) }}
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }}
        }}
    }}

    @Test
    fun compactIsIdempotent() {{
        for ((value, expected) in worked) {{
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }}
    }}

    @Test
    fun validationIsTotal() {{
        val chars = {ex}.codePoints().toArray().map {{ String(Character.toChars(it)) }}
        for (i in chars.indices) {{
            for (replacement in listOf("\\u00e9", "\\u20ac", "\\ud835\\udfd8", "\\u0000", "a", "Z", "-", " ")) {{
                val value = chars.toMutableList().also {{ it[i] = replacement }}.joinToString("")
                validate(value)
                compact(value)
            }}
        }}
        for (i in 0 until chars.size - 1) {{
            for (replacement in listOf("\\u00e9", "\\u00df", "\\u00d1", "\\ud835\\udfd8")) {{
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }}
        }}
        for (n in 0 until 40) {{
            for (c in listOf("0", "9", "A", "\\u00e9", "\\u20ac", "\\u00a7")) {{
                validate(c.repeat(n))
            }}
        }}
    }}

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {{
        expect({bad}, ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> {{ parse({bad}) }}
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }}
{"" if not extra else chr(10) + "    // Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + indent(extra, 4) + chr(10)}}}
'''


def readme_tests(c):
    blocks = []
    for n, (title, body) in enumerate(tutorial(c), 1):
        blocks.append(f"    /** README: {kdoc_text(title)} */\n    @Test\n    fun tutorial{n}() {{\n{indent(body, 8)}\n    }}")
    return f'''// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package {package(c)}

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {{
{(chr(10) + chr(10)).join(blocks)}
}}
'''


def pom(c):
    i = c.info
    repo = lc.REPOSITORY.format(name=c.pkg)
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <groupId>{GROUP}</groupId>
  <artifactId>{c.pkg}</artifactId>
  <version>{rs.VERSION}</version>
  <packaging>jar</packaging>

  <name>{c.pkg}</name>
  <description>{xml(f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published.")}</description>
  <url>{repo}</url>

  <licenses>
{chr(10).join(f"    <license><name>{n}</name></license>" for n in rs.LICENSE.split(" OR "))}
  </licenses>

  <developers>
    <developer>
      <name>{lc.AUTHOR}</name>
      <email>{lc.AUTHOR_EMAIL}</email>
    </developer>
  </developers>

  <scm>
    <url>{repo}</url>
    <connection>scm:git:{repo}.git</connection>
  </scm>

  <properties>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    <kotlin.version>{KOTLIN}</kotlin.version>
    <kotlin.compiler.jvmTarget>{JVM_TARGET}</kotlin.compiler.jvmTarget>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.jetbrains.kotlin</groupId>
      <artifactId>kotlin-stdlib</artifactId>
      <version>${{kotlin.version}}</version>
    </dependency>
    <dependency>
      <groupId>org.jetbrains.kotlin</groupId>
      <artifactId>kotlin-test-junit5</artifactId>
      <version>${{kotlin.version}}</version>
      <scope>test</scope>
    </dependency>
  </dependencies>

  <build>
    <sourceDirectory>src/main/kotlin</sourceDirectory>
    <testSourceDirectory>src/test/kotlin</testSourceDirectory>
    <plugins>
      <plugin>
        <groupId>org.jetbrains.kotlin</groupId>
        <artifactId>kotlin-maven-plugin</artifactId>
        <version>${{kotlin.version}}</version>
        <configuration>
          <jvmTarget>{JVM_TARGET}</jvmTarget>
          <args>
            <arg>-Werror</arg>
            <arg>-Wextra</arg>
            <arg>-Xjdk-release={JVM_TARGET}</arg>
          </args>
        </configuration>
        <executions>
          <execution>
            <id>compile</id>
            <goals><goal>compile</goal></goals>
          </execution>
          <execution>
            <id>test-compile</id>
            <goals><goal>test-compile</goal></goals>
          </execution>
        </executions>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>{COMPILER_PLUGIN}</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-surefire-plugin</artifactId>
        <version>{SUREFIRE_PLUGIN}</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-resources-plugin</artifactId>
        <version>{RESOURCES_PLUGIN}</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-jar-plugin</artifactId>
        <version>{JAR_PLUGIN}</version>
      </plugin>
    </plugins>
  </build>
</project>
'''


def xml(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def main():
    defs = lc.load_sections(HERE / "defs", "kt")
    helpers, order = lc.load_helpers(HERE / "helpers.kt")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-kotlin"
        out = lc.package_dir(c.crate, "kotlin")
        L = lang(c)
        src = out / "src" / "main" / "kotlin" / Path(*package(c).split("."))
        test = out / "src" / "test" / "kotlin" / Path(*package(c).split("."))
        lc.write(out / "pom.xml", pom(c))
        lc.write(src / "ErrorKind.kt", error_kind(c))
        lc.write(src / "IdentifierException.kt", exception(c))
        lc.write(src / f"{c.ty}.kt", source(c, defs[name], helpers, order))
        lc.write(test / f"{c.ty}Test.kt", tests(c, defs[name]))
        lc.write(test / "ReadmeTest.kt", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", "target/\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("kotlin"))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} Kotlin packages")


if __name__ == "__main__":
    main()
