#!/usr/bin/env python3
"""Generate one self-contained PHP (Composer) package per national identifier.

Each package is the PHP twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/php/defs/*.php (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/php/generate_php.py [slug-or-def-name ...]
Output: <crate>/<crate>-php/
"""

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

VENDOR = "publicprojects"
NAMESPACE = "PublicProjects"
PHP_MIN = "8.1"
PHPUNIT = "^10.5 || ^11.5"


def s(v):
    """A PHP string literal: single-quoted when possible, else double-quoted with escapes.
    Non-ASCII characters are kept as UTF-8 (PHP source is bytes, as the values are)."""
    if all(ord(ch) >= 32 and ord(ch) != 127 for ch in v):
        return "'" + v.replace("\\", "\\\\").replace("'", "\\'") + "'"
    out = []
    for ch in v:
        o = ord(ch)
        if ch in '\\"$':
            out.append("\\" + ch)
        elif o < 32 or o == 127:
            out.append("\\u{%x}" % o)
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def indent(text, n):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def doc(text, pad=""):
    """A PHPDoc block for one paragraph of prose."""
    return f"{pad}/**\n{lc.wrap(text.replace('*/', '*&#47;'), pad + ' * ')}\n{pad} */"


def ns(c):
    return f"{NAMESPACE}\\{c.ty}"


def tutorial(c):
    """(title, uses, body, expected output) for each README example."""
    ty = c.ty
    ex, bad = s(c.example), s(c.bad)
    msgs = "\n".join(f"    ErrorKind::{k} => {s(rs.USER_MESSAGES[k])}," for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", [ty], f"""$typed = {ex};
if ({ty}::validate($typed) === null) {{
    // Accept the value.
    echo "accepted\\n";
}}""", "accepted"),
        ("2. Tell the user what is wrong", [ty, "ErrorKind"], f"""$message = fn (ErrorKind $error): string => match ($error) {{
{msgs}
}};

$error = {ty}::validate({bad});
if ($error !== null) {{
    echo $message($error), "\\n";
}}""", rs.USER_MESSAGES["Characters"]),
        ("3. Keep the validated value", [ty], f"""$id = {ty}::parse({ex});
echo $id, "\\n";
echo 'stored ', strlen($id->value()), " characters\\n";""",
         f"{c.compact_example}\nstored {len(c.compact_example.encode())} characters"),
        ("4. Normalize before storing", [ty], f"""echo {ty}::compact({ex}), "\\n";""", c.compact_example),
        ("5. Check many values at once", [ty], f"""$inputs = [{ex}, {bad}, ''];
$accepted = array_values(array_filter($inputs, {ty}::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\\n";""", "1 2"),
        ("6. Catch an invalid value", [ty, "IdentifierException"], f"""try {{
    {ty}::parse({bad});
}} catch (IdentifierException $e) {{
    echo $e->kind()->name, "\\n";
    echo $e->getMessage(), "\\n";
}}
echo {ty}::tryParse({bad}) === null ? 'null' : 'parsed', "\\n";""",
         f"Characters\n{lc.MESSAGES['Characters']}\nnull"),
    ]


def readme_snippet(c, uses, body, output):
    use = "\n".join(f"use {ns(c)}\\{u};" for u in uses)
    out = "\n".join("// " + line for line in output.split("\n"))
    return f"{use}\n\n{body}\n\n// Prints:\n{out}"


def lang(c):
    ty = c.ty
    name = f"{VENDOR}/{c.pkg}"
    return {
        "lang": "PHP",
        "fence": "php",
        "title": c.pkg,
        "install": f"```sh\ncomposer require {name}\n```",
        "requirement": f"The package needs PHP {PHP_MIN} or later and no extension beyond the core. Its namespace is `{ns(c)}`, so it can be used alongside the other identifier packages of this family.",
        "quick": f"""use {ns(c)}\\{ty};

// A well-formed value passes.
{ty}::validate({s(c.example)}); // null
{ty}::isValid({s(c.example)}); // true

// A malformed value fails with the rule it broke.
{ty}::validate({s(c.bad)}); // ErrorKind::Characters""",
        "tutorial": [(t, readme_snippet(c, u, b, o)) for t, u, b, o in tutorial(c)],
        "result": lambda r: "null" if r == "Ok" else f"ErrorKind::{r}",
        "kind": lambda k: f"ErrorKind::{k}",
        "api_rows": [
            [f"`{ty}::validate(string $value): ?ErrorKind`", "Check a value; on failure, name the rule it broke."],
            [f"`{ty}::isValid(string $value): bool`", "Check a value when only yes or no matters."],
            [f"`{ty}::compact(string $value): string`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`."],
            ["`ErrorKind`", "A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description."],
            ["`IdentifierException`", "Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`."],
        ] + ([[f"`{ty}::luhnCheckPasses(string $value): bool`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "luhnCheckPasses",
        "null_note": "Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.",
        "design": [
            "**Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.",
            "**Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.",
        ],
        "development": "composer install\nvendor/bin/phpunit   # unit tests, worked examples and the README examples",
        "doc_word": "PHPDoc",
        "package_id": name,
        "source": f"src/{ty}.php",
        "names": {
            "compact_sig": f"{ty}::compact(string $value): string",
            "null_clause": "; never throws",
            "idempotent": "compact(compact($x)) === compact($x)",
            "validate_sig": f"{ty}::validate(string $value): ?ErrorKind",
            "valid_means": "`null`",
            "rust_map": "`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ErrorKind::K`",
        },
        "contract": [
            f"`{ty}::isValid($x)` is true exactly when `validate($x)` is `null`.",
            f"`{ty}::parse($x)` throws `IdentifierException` with `kind() === $e` exactly when `validate($x)` is `$e`; otherwise it holds `compact($x)`.",
            f"`{ty}::tryParse($x)` is `null` exactly when `parse` would throw.",
            "`value()`, `__toString()` and `jsonSerialize()` give the compact form; `equals` compares it.",
            "The constructor is private.",
        ],
    }


def header(c):
    return f"<?php\n\ndeclare(strict_types=1);\n\nnamespace {ns(c)};\n"


def error_kind(c):
    rows = [f"{doc(lc.kind_doc(k, c.errors), '    ')}\n    case {k} = {s(k)};" for k, _, _ in rs.ERRORS]
    arms = "\n".join(f"            self::{k} => {s(t)}," for k, _, t in rs.ERRORS)
    return f'''{header(c)}
/**
 * Why a {c.info['name_en']} ({c.info['country_en']}) failed validation: which rule it broke.
 *
 * {c.ty}::validate() reports the first rule broken. The cases are the same in every identifier
 * package of this family, and match the Rust crates' Error variants; each case's value is its
 * name. A case carries no part of the rejected input, so it is safe to log.
 */
enum ErrorKind: string
{{
{(chr(10) + chr(10)).join(rows)}

    /**
     * A short lower-case description of the rule, the same text as the Rust crate's Display.
     * It never carries any part of the input.
     */
    public function description(): string
    {{
        return match ($this) {{
{arms}
        }};
    }}
}}
'''


def exception(c):
    return f'''{header(c)}
use InvalidArgumentException;

/**
 * Thrown by {c.ty}::parse() for a value that {c.ty}::validate() rejects. Its kind() names the
 * rule broken and its message is that rule's ErrorKind::description(); neither contains any part
 * of the input, so it is safe to log.
 */
final class IdentifierException extends InvalidArgumentException
{{
    /**
     * Makes the exception for one rule.
     *
     * @param ErrorKind $kind the rule the value broke
     */
    public function __construct(private readonly ErrorKind $kind)
    {{
        parent::__construct($kind->description());
    }}

    /**
     * The rule the value broke.
     */
    public function kind(): ErrorKind
    {{
        return $this->kind;
    }}
}}
'''


def source(c, pdef, helpers, order):
    ty = c.ty
    i = c.info
    code = pdef["code"]
    if not re.search(r"function compactUnchecked\(", code):
        code += "\n/**\n * Separators removed; see compact().\n */\nprivate static function compactUnchecked(string $value): string\n{\n    return self::stripSeparators($value);\n}\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(f"     * - ErrorKind::{k}: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    ex, cex = s(c.example), s(c.compact_example)
    return f'''{header(c)}
use JsonSerializable;
use Stringable;

/**
{lc.wrap(f"A {i['name_en']} ({i['country_en']}) that has passed validate(), held in its compact form, together with the static methods that validate one.", ' * ')}
 *
{lc.wrap(f"{i['name']} ({i['country']}). " + rs.md_doc(c.meta['doc'], 'luhnCheckPasses').replace('*/', '*&#47;'), ' * ')}
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
{lc.wrap(f"This package is the PHP twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md.", ' * ')}
 *
 * ```php
 * {ty}::validate({ex}); // null
 * {ty}::parse({ex})->value(); // {cex}
 * ```
 */
final class {ty} implements JsonSerializable, Stringable
{{
    private function __construct(private readonly string $value)
    {{
    }}

    /**
{lc.wrap(f"Validates a {i['name_en']} ({i['country_en']}). The value is first reduced to its compact() form; the rules then run in order and the first one broken is returned. The errors this identifier can report, in that order:", '     * ')}
     *
{errs}
     *
     * @param string $value the identifier as typed or stored, with or without separators
     * @return ErrorKind|null null when every rule passes, otherwise the first rule broken. A
     *     passing value is well formed; it is not proof that the identifier was issued.
     */
    public static function validate(string $value): ?ErrorKind
    {{
        // Separators are removed first, then the identifier's own rules run on what remains.
        return self::validateCompact(self::compactUnchecked($value));
    }}

    /**
     * True when validate() accepts the identifier.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function isValid(string $value): bool
    {{
        return self::validate($value) === null;
    }}

    /**
{lc.wrap(c.compact_rule, '     * ')}
     *
     * validate() calls this first, and {ty} stores its result. It never fails on a string:
     * validation, not normalization, decides whether a value is acceptable. Applying it twice
     * gives the same result as applying it once.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function compact(string $value): string
    {{
        return self::compactUnchecked($value);
    }}

    /**
     * Validates the identifier and keeps its compact() form.
     *
     * @param string $value the identifier as typed or stored
     * @throws IdentifierException naming the first rule broken
     */
    public static function parse(string $value): self
    {{
        $error = self::validate($value);
        if ($error !== null) {{
            throw new IdentifierException($error);
        }}
        return new self(self::compactUnchecked($value));
    }}

    /**
     * Like parse(), but returns null instead of throwing for an invalid value.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function tryParse(string $value): ?self
    {{
        return self::isValid($value) ? new self(self::compactUnchecked($value)) : null;
    }}

    /**
     * The identifier in its compact() form.
     */
    public function value(): string
    {{
        return $this->value;
    }}

    /**
     * True when $other is a {ty} holding the same compact form.
     */
    public function equals(mixed $other): bool
    {{
        return $other instanceof self && $other->value === $this->value;
    }}

    /**
     * The compact() form, without separators.
     */
    public function __toString(): string
    {{
        return $this->value;
    }}

    /**
     * The compact() form, so json_encode() writes the identifier as a string.
     */
    public function jsonSerialize(): string
    {{
        return $this->value;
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


def tests(c, pdef):
    ty = c.ty
    worked = "\n".join(f"            [{s(v)}, {('null' if r == 'Ok' else 'ErrorKind::' + r)}]," for v, r in c.examples)
    extra = re.sub(r"\bIdentifier::", f"{ty}::", pdef["tests"])
    ex, bad = s(c.example), s(c.bad)
    return f'''<?php

declare(strict_types=1);

namespace {ns(c)}\\Tests;

use PHPUnit\\Framework\\Attributes\\DataProvider;
use PHPUnit\\Framework\\TestCase;
use {ns(c)}\\ErrorKind;
use {ns(c)}\\IdentifierException;
use {ns(c)}\\{ty};

final class {ty}Test extends TestCase
{{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{{string, ?ErrorKind}}>
     */
    public static function worked(): array
    {{
        return [
{worked}
        ];
    }}

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {{
        self::assertSame($expected, {ty}::validate($value), $value);
    }}

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {{
        $this->expect({ex}, null);
        self::assertTrue({ty}::isValid({ex}));
        $id = {ty}::parse({ex});
        self::assertSame({ty}::compact({ex}), $id->value());
        self::assertSame({s(c.compact_example)}, $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = {ty}::tryParse({ex});
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals({ty}::parse({ty}::compact({ex}))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame({s(json.dumps(c.compact_example, ensure_ascii=False))}, json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }}

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {{
        $this->expect($value, $expected);
        self::assertSame($expected === null, {ty}::isValid($value));
        if ($expected === null) {{
            self::assertSame({ty}::compact($value), {ty}::parse($value)->value());
        }} else {{
            try {{
                {ty}::parse($value);
                self::fail('parse accepted an invalid value');
            }} catch (IdentifierException $e) {{
                self::assertSame($expected, $e->kind());
            }}
            self::assertNull({ty}::tryParse($value));
        }}
    }}

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {{
        $once = {ty}::compact($value);
        self::assertSame($once, {ty}::compact($once));
        $this->expect($once, $expected);
    }}

    public function testValidationIsTotal(): void
    {{
        $chars = preg_split('//u', {ex}, -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {{
            foreach (['é', '€', '𝟘', "\\0", 'a', 'Z', '-', ' '] as $replacement) {{
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }}
        }}
        for ($i = 0; $i + 1 < $n; $i++) {{
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {{
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }}
        }}
        for ($k = 0; $k < 40; $k++) {{
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {{
                $values[] = str_repeat($c, $k);
            }}
        }}
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\\xff\\xfe";
        foreach ($values as $value) {{
            $result = {ty}::validate($value);
            self::assertSame($result === null, {ty}::isValid($value));
            $once = {ty}::compact($value);
            self::assertSame($once, {ty}::compact($once));
            self::assertSame($result, {ty}::validate($once));
        }}
    }}

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {{
        $this->expect({bad}, ErrorKind::Characters);
        try {{
            {ty}::parse({bad});
            self::fail('parse accepted an invalid value');
        }} catch (IdentifierException $e) {{
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }}
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {{
            self::assertSame($kind->name, $kind->value);
        }}
    }}
{"" if not extra else chr(10) + "    // Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + indent(extra, 4) + chr(10)}}}
'''


def readme_tests(c):
    blocks = []
    for n, (title, _, body, output) in enumerate(tutorial(c), 1):
        blocks.append(f"    /**\n     * README: {title}\n     */\n    public function testTutorial{n}(): void\n    {{\n"
                      f"        $this->expectOutputString({s(output + chr(10))});\n\n{indent(body, 8)}\n    }}")
    return f'''<?php

// The README's code examples, run as tests (with checked output) so that the README cannot drift
// from the code. Generated from the same snippets as the README.

declare(strict_types=1);

namespace {ns(c)}\\Tests;

use PHPUnit\\Framework\\TestCase;
use {ns(c)}\\ErrorKind;
use {ns(c)}\\IdentifierException;
use {ns(c)}\\{c.ty};

final class ReadmeTest extends TestCase
{{
{(chr(10) + chr(10)).join(blocks)}
}}
'''


def composer(c):
    i = c.info
    data = {
        "name": f"{VENDOR}/{c.pkg}",
        "description": f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published.",
        "type": "library",
        "keywords": ["validation", "national-identifier", i["iso"].lower()],
        "homepage": lc.pkg_url(c, "php"),
        "license": rs.LICENSE.split(" OR "),
        "authors": [{"name": lc.AUTHOR, "email": lc.AUTHOR_EMAIL}],
        "require": {"php": f">={PHP_MIN}"},
        "require-dev": {"phpunit/phpunit": PHPUNIT},
        "autoload": {"psr-4": {f"{ns(c)}\\": "src/"}},
        "autoload-dev": {"psr-4": {f"{ns(c)}\\Tests\\": "tests/"}},
        "scripts": {"test": "phpunit"},
        "config": {"sort-packages": True},
    }
    return json.dumps(data, indent=4, ensure_ascii=False) + "\n"


def root_composer(c):
    """composer.json at the identifier repository's root, so Composer and Packagist can install the
    package from the repository URL; its autoload points into implementations/php."""
    data = json.loads(composer(c))
    for key in ("require-dev", "autoload-dev", "scripts", "config"):
        data.pop(key, None)
    data["autoload"] = {"psr-4": {f"{ns(c)}\\": "implementations/php/src/"}}
    return json.dumps(data, indent=4, ensure_ascii=False) + "\n"


def phpunit_xml(c):
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<phpunit xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:noNamespaceSchemaLocation="vendor/phpunit/phpunit/phpunit.xsd"
         bootstrap="vendor/autoload.php"
         cacheDirectory=".phpunit.cache"
         colors="true"
         beStrictAboutOutputDuringTests="true"
         failOnEmptyTestSuite="true"
         failOnWarning="true"
         failOnNotice="true"
         failOnDeprecation="true"
         failOnRisky="true">
  <testsuites>
    <testsuite name="{c.pkg}">
      <directory>tests</directory>
    </testsuite>
  </testsuites>
  <source>
    <include>
      <directory>src</directory>
    </include>
  </source>
</phpunit>
'''


def main():
    defs = lc.load_sections(HERE / "defs", "php")
    helpers, order = lc.load_helpers(HERE / "helpers.php")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-php"
        out = lc.package_dir(c.crate, "php")
        L = lang(c)
        lc.write(out / "composer.json", composer(c))
        lc.write(lc.identifier_root(out) / "composer.json", root_composer(c))
        lc.write(out / "phpunit.xml.dist", phpunit_xml(c))
        lc.write(out / "src" / "ErrorKind.php", error_kind(c))
        lc.write(out / "src" / "IdentifierException.php", exception(c))
        lc.write(out / "src" / f"{c.ty}.php", source(c, defs[name], helpers, order))
        lc.write(out / "tests" / f"{c.ty}Test.php", tests(c, defs[name]))
        lc.write(out / "tests" / "ReadmeTest.php", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", "/vendor/\n/composer.lock\n/.phpunit.cache/\n/.phpunit.result.cache\n")
        lc.write_ci(out, "php")
        lc.copy_license(out)
        count += 1
    print(f"generated {count} PHP packages")


if __name__ == "__main__":
    main()
