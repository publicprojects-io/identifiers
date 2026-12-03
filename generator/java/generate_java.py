#!/usr/bin/env python3
"""Generate one self-contained Java (Maven) package per national identifier.

Each package is the Java twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/java/defs/*.java (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/java/generate_java.py [slug-or-def-name ...]
Output: <crate>/<crate>-java/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

GROUP = "io.publicprojects"
JAVA_RELEASE = "17"
JUNIT = "5.11.0"
COMPILER_PLUGIN = "3.13.0"
SUREFIRE_PLUGIN = "3.2.5"
JAR_PLUGIN = "3.4.1"
RESOURCES_PLUGIN = "3.3.1"


def s(v):
    return lc.json_str(v)


def upper(kind):
    return kind.upper()


def indent(text, n):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def html(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def javadoc(text, pad=""):
    return f"{pad}/**\n{lc.wrap(html(text), pad + ' * ')}\n{pad} */"


def package(c):
    return f"{GROUP}.{c.lib}"


def tutorial(c):
    ty = c.ty
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    msgs = "\n".join(f"        case {upper(k)} -> {s(rs.USER_MESSAGES[k])};" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""String typed = {ex};
if ({ty}.validate(typed).isEmpty()) {{
    // Accept the value.
}}
assertTrue({ty}.isValid(typed));"""),
        ("2. Tell the user what is wrong", f"""java.util.function.Function<ErrorKind, String> message = error -> switch (error) {{
{msgs}
}};

Optional<ErrorKind> error = {ty}.validate({bad});
assertEquals({s(rs.USER_MESSAGES["Characters"])}, error.map(message).orElse(""));"""),
        ("3. Keep the validated value", f"""{ty} id = {ty}.parse({ex});
assertEquals({cex}, id.value());
assertEquals("stored {len(c.compact_example)} characters", "stored " + id.value().length() + " characters");"""),
        ("4. Normalize before storing", f"""assertEquals({cex}, {ty}.compact({ex}));"""),
        ("5. Check many values at once", f"""List<String> inputs = List.of({ex}, {bad}, "");
List<String> accepted = inputs.stream().filter({ty}::isValid).toList();
assertEquals(List.of({ex}), accepted);

long problems = inputs.stream().map({ty}::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);"""),
        ("6. Catch an invalid value", f"""IdentifierException thrown = assertThrows(IdentifierException.class, () -> {ty}.parse({bad}));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue({ty}.tryParse({bad}).isEmpty());"""),
    ]


def readme_snippet(c, body):
    return (f"import {package(c)}.{c.ty};\nimport {package(c)}.ErrorKind;\nimport {package(c)}.IdentifierException;\n"
            "import java.util.List;\nimport java.util.Optional;\nimport static org.junit.jupiter.api.Assertions.*;\n\n" + body)


def lang(c):
    ty = c.ty
    art = c.pkg
    return {
        "lang": "Java",
        "fence": "java",
        "title": art,
        "install": f"""Maven:

```xml
<dependency>
  <groupId>{GROUP}</groupId>
  <artifactId>{art}</artifactId>
  <version>{rs.VERSION}</version>
</dependency>
```

Gradle:

```kotlin
implementation("{GROUP}:{art}:{rs.VERSION}")
```""",
        "requirement": f"The package needs Java {JAVA_RELEASE} or later. Its Java package is `{package(c)}` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.",
        "quick": f"""import {package(c)}.{ty};

// A well-formed value passes.
{ty}.validate({s(c.example)}); // Optional.empty
{ty}.isValid({s(c.example)}); // true

// A malformed value fails with the rule it broke.
{ty}.validate({s(c.bad)}); // Optional[CHARACTERS]""",
        "tutorial": [(t, readme_snippet(c, b)) for t, b in tutorial(c)],
        "result": lambda r: "Optional.empty()" if r == "Ok" else f"Optional.of(ErrorKind.{upper(r)})",
        "kind": lambda k: f"ErrorKind.{upper(k)}",
        "api_rows": [
            [f"`{ty}.validate(String) : Optional<ErrorKind>`", "Check a value; on failure, name the rule it broke."],
            [f"`{ty}.isValid(String) : boolean`", "Check a value when only yes or no matters."],
            [f"`{ty}.compact(String) : String`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`."],
            ["`ErrorKind`", "`CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description."],
            ["`IdentifierException`", "Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`."],
        ] + ([[f"`{ty}.luhnCheckPasses(String) : boolean`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "luhnCheckPasses",
        "null_note": "A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.",
        "design": [
            "**Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.",
        ],
        "development": "mvn verify        # compile with all lint warnings as errors, then run the tests\nmvn javadoc:javadoc",
        "doc_word": "Javadoc",
        "package_id": f"{GROUP}:{art}",
        "source": f"src/main/java/{package(c).replace('.', '/')}/{ty}.java",
        "names": {
            "compact_sig": f"{ty}.compact(String value) : String",
            "null_clause": "; throws `NullPointerException` only for null",
            "idempotent": "compact(compact(x)).equals(compact(x))",
            "validate_sig": f"{ty}.validate(String value) : Optional<ErrorKind>",
            "valid_means": "`Optional.empty()`",
            "rust_map": "`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`",
        },
        "contract": [
            f"`{ty}.isValid(x)` is true exactly when `validate(x)` is empty.",
            f"`{ty}.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.",
            f"`{ty}.tryParse(x)` is empty exactly when `parse` would throw.",
            "`value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.",
            "The constructor is private.",
        ],
    }


def error_kind(c):
    rows = []
    for k, _, t in rs.ERRORS:
        rows.append(f"{javadoc(lc.kind_doc(k, c.errors), '    ')}\n    {upper(k)}({s(t)}),")
    body = "\n\n".join(rows).rstrip(",") + ";"
    return f'''package {package(c)};

/**
 * Why a {html(c.info['name_en'])} ({html(c.info['country_en'])}) failed validation: which rule it
 * broke.
 *
 * <p>{{@link {c.ty}#validate}} reports the first rule broken. The constants are the same in every
 * identifier package of this family, and match the Rust crates' {{@code Error}} variants. A
 * constant carries no part of the rejected input, so it is safe to log.
 */
public enum ErrorKind {{
{body}

    private final String description;

    ErrorKind(String description) {{
        this.description = description;
    }}

    /**
     * A short lower-case description of the rule, the same text as the Rust crate's
     * {{@code Display}}. It never carries any part of the input.
     *
     * @return the fixed description of the rule
     */
    public String description() {{
        return description;
    }}
}}
'''


def exception(c):
    return f'''package {package(c)};

/**
 * Thrown by {{@link {c.ty}#parse(String)}} for a value that {{@link {c.ty}#validate(String)}}
 * rejects. Its {{@link #kind()}} names the rule broken and its message is that rule's
 * {{@link ErrorKind#description()}}; neither contains any part of the input, so it is safe to log.
 */
public final class IdentifierException extends IllegalArgumentException {{
    private static final long serialVersionUID = 1L;

    /** The rule the value broke. */
    private final ErrorKind kind;

    /**
     * Makes the exception for one rule.
     *
     * @param kind the rule the value broke
     */
    public IdentifierException(ErrorKind kind) {{
        super(kind.description());
        this.kind = kind;
    }}

    /**
     * The rule the value broke.
     *
     * @return the rule
     */
    public ErrorKind kind() {{
        return kind;
    }}
}}
'''


def package_info(c):
    i = c.info
    errs = "\n".join(f" *   <li>{{@link ErrorKind#{upper(k)}}}: {html(rs.ERROR_GUIDE[k])}.</li>" for k in c.errors)
    return f'''/**
 * Validate the {html(i['name_en'])} of {html(i['country_en'])} ({html(i['name'])}).
 *
 * <p>{lc.wrap(html(i['description']), ' * ').lstrip(' *')}
 *
 * <p>{lc.wrap(html(rs.md_doc(c.meta['doc'], 'luhnCheckPasses')), ' * ').lstrip(' *')}
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
{errs}
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {{@code {c.crate}}}: same rules, same error
 * kinds, same worked examples. The contract is in {{@code spec/index.md}}.
 */
package {package(c)};
'''


def module_info(c):
    return f'''/** Validate the {html(c.info['name_en'])} of {html(c.info['country_en'])}. */
module {package(c)} {{
    exports {package(c)};
}}
'''


def source(c, jdef, helpers, order):
    ty = c.ty
    i = c.info
    code = jdef["code"]
    if not re.search(r"\bString compactUnchecked\(", code):
        code += "\n/** Separators removed; see {@link #compact(String)}. */\nprivate static String compactUnchecked(String value) {\n    return stripSeparators(value);\n}\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(f"     *   <li>{{@link ErrorKind#{upper(k)}}}: {html(rs.ERROR_GUIDE[k])}.</li>" for k in c.errors)
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    return f'''package {package(c)};

import java.util.Objects;
import java.util.Optional;

/**
{lc.wrap(html(f"A {i['name_en']} ({i['country_en']}) that has passed validate, held in its compact form, together with the static methods that validate one."), ' * ')}
 *
 * <p>{lc.wrap(html(rs.md_doc(c.meta['doc'], 'luhnCheckPasses')), ' * ').lstrip(' *')}
 *
 * <p>The constructor is private: the only ways to make a value are {{@link #parse(String)}} and
 * {{@link #tryParse(String)}}, and both validate first, so holding one proves the value is well
 * formed. Equality uses the compact form, so two spellings of the same identifier are equal.
 *
 * <pre>{{@code
 * {ty}.validate({html(ex)}); // Optional.empty
 * {ty}.parse({html(ex)}).value(); // {html(cex)}
 * }}</pre>
 */
public final class {ty} implements Comparable<{ty}> {{
    private final String value;

    private {ty}(String value) {{
        this.value = value;
    }}

    /**
     * Validates a {html(i['name_en'])} ({html(i['country_en'])}). The value is first reduced to
     * its {{@link #compact(String)}} form; the rules then run in order and the first one broken is
     * returned. The errors this identifier can report, in that order:
     *
     * <ul>
{errs}
     * </ul>
     *
     * @param value the identifier as typed or stored, with or without separators
     * @return empty when every rule passes, otherwise the first rule broken. A passing value is
     *     well formed; it is not proof that the identifier was issued.
     * @throws NullPointerException if {{@code value}} is null
     */
    public static Optional<ErrorKind> validate(String value) {{
        Objects.requireNonNull(value, "value");
        // Separators are removed first, then the identifier's own rules run on what remains.
        return Optional.ofNullable(validateCompact(compactUnchecked(value)));
    }}

    /**
     * True when {{@link #validate(String)}} accepts the identifier.
     *
     * @param value the identifier as typed or stored
     * @return whether the identifier is well formed
     * @throws NullPointerException if {{@code value}} is null
     */
    public static boolean isValid(String value) {{
        return validate(value).isEmpty();
    }}

    /**
{lc.wrap(html(c.compact_rule), '     * ')}
     *
     * <p>{{@link #validate(String)}} calls this first, and {{@link {ty}}} stores its result. It
     * never fails on a string: validation, not normalization, decides whether a value is
     * acceptable. Applying it twice gives the same result as applying it once.
     *
     * @param value the identifier as typed or stored
     * @return the compact form
     * @throws NullPointerException if {{@code value}} is null
     */
    public static String compact(String value) {{
        Objects.requireNonNull(value, "value");
        return compactUnchecked(value);
    }}

    /**
     * Validates the identifier and keeps its {{@link #compact(String)}} form.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier
     * @throws IdentifierException naming the first rule broken
     * @throws NullPointerException if {{@code value}} is null
     */
    public static {ty} parse(String value) {{
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        ErrorKind error = validateCompact(normalized);
        if (error != null) {{
            throw new IdentifierException(error);
        }}
        return new {ty}(normalized);
    }}

    /**
     * Like {{@link #parse(String)}}, but returns an empty {{@code Optional}} instead of throwing
     * for an invalid value.
     *
     * @param value the identifier as typed or stored
     * @return the validated identifier, or empty
     * @throws NullPointerException if {{@code value}} is null
     */
    public static Optional<{ty}> tryParse(String value) {{
        Objects.requireNonNull(value, "value");
        String normalized = compactUnchecked(value);
        return validateCompact(normalized) == null ? Optional.of(new {ty}(normalized)) : Optional.empty();
    }}

    /**
     * The identifier in its {{@link #compact(String)}} form.
     *
     * @return the compact form
     */
    public String value() {{
        return value;
    }}

    /** True when both hold the same compact form. */
    @Override
    public boolean equals(Object other) {{
        return other instanceof {ty} that && value.equals(that.value);
    }}

    @Override
    public int hashCode() {{
        return value.hashCode();
    }}

    /** Orders by the compact form. */
    @Override
    public int compareTo({ty} other) {{
        return value.compareTo(other.value);
    }}

    /** The {{@link #compact(String)}} form, without separators. */
    @Override
    public String toString() {{
        return value;
    }}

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


def tests(c, jdef):
    ty = c.ty
    worked = ",\n".join(f"            new Object[] {{{s(v)}, {('null' if r == 'Ok' else 'ErrorKind.' + upper(r))}}}" for v, r in c.examples)
    extra = jdef["tests"]
    ex, bad = s(c.example), s(c.bad)
    return f'''package {package(c)};

import static {package(c)}.{ty}.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class {ty}Test {{
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {{
        return Stream.of(
{worked});
    }}

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {{
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }}

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {{
        expect({ex}, null);
        assertTrue(isValid({ex}));
        {ty} id = parse({ex});
        assertEquals(compact({ex}), id.value());
        assertEquals({s(c.compact_example)}, id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse({ex}));
        assertEquals(id.hashCode(), tryParse({ex}).orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse({ex})));
    }}

    @ParameterizedTest
    @MethodSource("worked")
    void workedExamples(String value, ErrorKind expected) {{
        expect(value, expected);
        assertEquals(expected == null, isValid(value));
        if (expected == null) {{
            assertEquals(compact(value), parse(value).value());
        }} else {{
            IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse(value));
            assertEquals(expected, thrown.kind());
            assertTrue(tryParse(value).isEmpty());
        }}
    }}

    @ParameterizedTest
    @MethodSource("worked")
    void compactIsIdempotent(String value, ErrorKind expected) {{
        String once = compact(value);
        assertEquals(once, compact(once));
        expect(once, expected);
    }}

    @Test
    void validationIsTotal() {{
        String[] chars = {ex}.codePoints().mapToObj(Character::toString).toArray(String[]::new);
        for (int i = 0; i < chars.length; i++) {{
            for (String replacement : List.of("\\u00e9", "\\u20ac", "\\ud835\\udfd8", "\\u0000", "a", "Z", "-", " ")) {{
                String[] copy = chars.clone();
                copy[i] = replacement;
                String value = String.join("", copy);
                assertDoesNotThrow(() -> validate(value));
                assertDoesNotThrow(() -> compact(value));
            }}
        }}
        for (int i = 0; i + 1 < chars.length; i++) {{
            for (String replacement : List.of("\\u00e9", "\\u00df", "\\u00d1", "\\ud835\\udfd8")) {{
                String value = String.join("", Arrays.copyOfRange(chars, 0, i)) + replacement
                        + String.join("", Arrays.copyOfRange(chars, i + 2, chars.length));
                assertDoesNotThrow(() -> validate(value));
            }}
        }}
        for (int n = 0; n < 40; n++) {{
            for (String c : List.of("0", "9", "A", "\\u00e9", "\\u20ac", "\\u00a7")) {{
                String value = c.repeat(n);
                assertDoesNotThrow(() -> validate(value));
            }}
        }}
        assertThrows(NullPointerException.class, () -> validate(null));
        assertThrows(NullPointerException.class, () -> compact(null));
        assertThrows(NullPointerException.class, () -> parse(null));
    }}

    @Test
    void errorsNameTheRuleAndNeverEchoTheInput() {{
        expect({bad}, ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse({bad}));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertEquals(ErrorKind.CHARACTERS.description(), thrown.getMessage());
        assertFalse(thrown.getMessage().contains("\\u00a7"));
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description());
        assertEquals(
                List.of(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
                List.of(ErrorKind.values()));
    }}
{"" if not extra else chr(10) + "    // Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + indent(extra, 4) + chr(10)}}}
'''


def readme_tests(c):
    blocks = []
    for n, (title, body) in enumerate(tutorial(c), 1):
        blocks.append(f"    /** README: {html(title)} */\n    @Test\n    void tutorial{n}() {{\n{indent(body, 8)}\n    }}")
    return f'''// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package {package(c)};

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class {c.ty}ReadmeTest {{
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
  <description>{html(f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published.")}</description>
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
    <maven.compiler.release>{JAVA_RELEASE}</maven.compiler.release>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.junit.jupiter</groupId>
      <artifactId>junit-jupiter</artifactId>
      <version>{JUNIT}</version>
      <scope>test</scope>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>{COMPILER_PLUGIN}</version>
        <configuration>
          <compilerArgs>
            <arg>-Xlint:all</arg>
            <arg>-Werror</arg>
          </compilerArgs>
        </configuration>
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


def main():
    defs = lc.load_sections(HERE / "defs", "java")
    helpers, order = lc.load_helpers(HERE / "helpers.java")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-java"
        out = lc.package_dir(c.crate, "java")
        L = lang(c)
        src = out / "src" / "main" / "java" / Path(*package(c).split("."))
        test = out / "src" / "test" / "java" / Path(*package(c).split("."))
        lc.write(out / "pom.xml", pom(c))
        lc.write(out / "src" / "main" / "java" / "module-info.java", module_info(c))
        lc.write(src / "package-info.java", package_info(c))
        lc.write(src / "ErrorKind.java", error_kind(c))
        lc.write(src / "IdentifierException.java", exception(c))
        lc.write(src / f"{c.ty}.java", source(c, defs[name], helpers, order))
        lc.write(test / f"{c.ty}Test.java", tests(c, defs[name]))
        lc.write(test / f"{c.ty}ReadmeTest.java", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", "target/\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("java"))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} Java packages")


if __name__ == "__main__":
    main()
