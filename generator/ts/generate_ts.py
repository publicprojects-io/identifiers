#!/usr/bin/env python3
"""Generate one self-contained TypeScript package per national identifier.

Each package is the TypeScript twin of the Rust crate of the same identifier: the same rules,
the same error kinds, the same worked examples. Names, documentation, examples and the
compaction note come from the Rust definitions (generator/defs/*.rs) through generate.py, so the
two languages cannot drift; only the validator code and any extra tests come from
generator/ts/defs/*.ts. Packages share no code: each carries its own copy of the helpers it uses.

Usage: python3 -I generator/ts/generate_ts.py [slug-or-def-name ...]   (from the workspace root)
Output: <crate>/<crate>-typescript/
"""

import json
import re
import shutil
import sys
from pathlib import Path

TS_HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(TS_HERE.parent))
import generate as rs  # noqa: E402  (the Rust generator: loaders, metadata and Ctx)

ROOT = rs.ROOT
TS_VERSION = "7.0.2"
VITEST_VERSION = "5.1.2"
TYPES_NODE_VERSION = "26.6.11"
REPOSITORY = "https://github.com/publicprojects-io/{name}"
NPM_SCOPE = "@publicprojects"
KINDS = [name for name, _, _ in rs.ERRORS]


def camel(name):
    head, *tail = name.split("_")
    return head + "".join(t.capitalize() for t in tail)


def ts_str(s):
    return json.dumps(s, ensure_ascii=False)


def load_ts_defs():
    """TypeScript def sections by def name: {"code": ..., "tests": ...}."""
    out = {}
    for path in sorted((TS_HERE / "defs").glob("*.ts")):
        for section in re.split(r"^// ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name, body = section.split("\n", 1)
            code, _, tests = body.partition("// TESTS\n")
            out[name.strip()] = {"code": code.strip() + "\n", "tests": tests.strip()}
    return out


def rust_def_names():
    """Rust def name for each slug (a shared def such as nhs-number serves several slugs)."""
    names = {}
    for path in sorted((rs.HERE / "defs").glob("*.rs")):
        for section in re.split(r"^// ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name = section.split("\n", 1)[0].strip()
            shared = re.search(r"^// SHARED by (.*(?:\n// (?![A-Z]+:).*)*)", section, flags=re.M)
            slugs = [name]
            if shared:
                slugs = [s.strip() for s in shared.group(1).replace("// ", "").replace("\n", ",").split(",") if s.strip()]
            for slug in slugs:
                names[slug] = name
    return names


def load_ts_helpers():
    helpers, order = {}, []
    text = (TS_HERE / "helpers.ts").read_text(encoding="utf-8")
    for section in re.split(r"^// ---- ", text, flags=re.M)[1:]:
        header, body = section.split("\n", 1)
        name, _, deps = header.partition(":")
        helpers[name.strip()] = (deps.split(), body.strip() + "\n")
        order.append(name.strip())
    return helpers, order


def ts_result(result):
    return "{ valid: true }" if result == "Ok" else f'{{ valid: false, error: "{result}" }}'


def jsdoc(markdown, indent=""):
    """Markdown as a /** ... */ block, prose wrapped at 100 columns."""
    body = rs.doc_lines(markdown, indent + " * ")
    return f"{indent}/**\n{body}\n{indent} */"


# ---------------------------------------------------------------------------------------------
# Snippets shared by the README and test/readme.test.ts, so the README cannot drift.

def tutorial(c, P):
    ex, bad = ts_str(c.example), ts_str(rs.bad_characters_example(c.example))
    msgs = "\n".join(f'        case "{k}":\n            return {ts_str(rs.USER_MESSAGES[k])};' for k in KINDS)
    return [
        ("Quick start", "validate, isValid", f"""// A well-formed value passes.
assert.deepEqual(validate({ex}), {{ valid: true }});
assert.equal(isValid({ex}), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate({bad}), {{ valid: false, error: "Characters" }});"""),
        ("1. Validate what the user typed", "validate", f"""const typed = {ex};
const result = validate(typed);
if (result.valid) {{
    // Accept the value.
}}
assert.equal(result.valid, true);"""),
        ("2. Tell the user what is wrong", "validate, type ErrorKind", f"""function message(error: ErrorKind): string {{
    switch (error) {{
{msgs}
    }}
}}

const result = validate({bad});
assert.equal(result.valid ? "" : message(result.error), {ts_str(rs.USER_MESSAGES["Characters"])});"""),
        ("3. Keep the validated value", f"{c.ty}", f"""function record(id: {c.ty}): string {{
    return `stored ${{id.value.length}} characters`;
}}

const id = {c.ty}.parse({ex});
assert.equal(id.value, {ts_str(c.compact_example)});
assert.equal(record(id), "stored {len(c.compact_example)} characters");"""),
        ("4. Normalize before storing", "compact", f"""assert.equal(compact({ex}), {ts_str(c.compact_example)});"""),
        ("5. Check many values at once", "isValid, validate", f"""const inputs = [{ex}, {bad}, ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, [{ex}]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);"""),
        ("6. Catch an invalid value", f"{c.ty}, IdentifierError", f"""try {{
    {c.ty}.parse({bad});
    assert.fail("expected an IdentifierError");
}} catch (error) {{
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}}
assert.equal({c.ty}.tryParse({bad}), undefined);"""),
    ]


def import_line(c, names):
    return f'import assert from "node:assert/strict";\nimport {{ {names} }} from "{c.npm}";'


# ---------------------------------------------------------------------------------------------
# src/index.ts

def module_doc(c):
    i = c.info
    rules = "\n".join(f'- `"{e}"`: {rs.ERROR_GUIDE[e]}.' for e in c.errors)
    return jsdoc(f"""# {i['name_en']} — {i['country_en']}

Validate the {i['name_en']} of {i['country_en']} ({i['name']}).

{i['description']}

**Where to find it:** {i['where']}

| | |
|---|---|
| Country | {i['country_en']} ({i['country']}), ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes, verified by this package" if c.has_check else "none published; format rules only"} |

## Format

{rs.md_doc(c.fmt or c.meta['doc'], 'luhnCheckPasses')}

## Validation rules

{rs.md_doc(c.meta['doc'], 'luhnCheckPasses')}

The rules are tried in order and the first one broken is reported:

{rules}

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

## Example

```ts
import {{ validate, {c.ty} }} from "{c.npm}";

validate({ts_str(c.example)}); // {{ valid: true }}
{c.ty}.parse({ts_str(c.example)}).value; // {ts_str(c.compact_example)}
```

This package is the TypeScript twin of the Rust crate `{c.crate}`: same rules, same error
kinds, same worked examples. The contract is in `spec/index.md`.

@packageDocumentation""")


def index_ts(c, tsdef, helpers, order):
    code = tsdef["code"]
    if re.search(r"\bfunction compact\(", code):
        code = re.sub(r"\bcompact\(", "compactUnchecked(", code)
    else:
        code += "\n/** Separators removed; see the exported `compact`. */\nfunction compactUnchecked(value: string): string {\n    return stripSeparators(value);\n}\n"
    code_nc = rs.strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"\b{n}\(", code_nc)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    helper_code = "\n".join(helpers[n][1] for n in order if n in used)
    errs = "\n".join(f' * - `"{e}"`: {rs.ERROR_GUIDE[e]}.' for e in c.errors)
    reach = "\n".join(f' * - `"{k}"`: {"reported for " + rs.ERROR_GUIDE[k] if k in c.errors else "never reported by this identifier"}.' for k in KINDS)
    messages = "\n".join(f"    {k}: {ts_str(t)}," for k, _, t in rs.ERRORS)
    ex, bad = ts_str(c.example), ts_str(rs.bad_characters_example(c.example))
    return f'''{module_doc(c)}

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
{reach}
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/**
 * A short lower-case description of each {{@link ErrorKind}}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```ts
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 */
export const ERROR_MESSAGES: Readonly<Record<ErrorKind, string>> = Object.freeze({{
{messages}
}});

/**
 * The result of {{@link validate}}: valid, or invalid with the first rule broken.
 */
export type ValidationResult =
    | {{ readonly valid: true }}
    | {{ readonly valid: false; readonly error: ErrorKind }};

/**
 * Thrown by {{@link {c.ty}.parse}} for a value that {{@link validate}} rejects. Its `kind` names
 * the rule broken and its `message` is {{@link ERROR_MESSAGES}}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```ts
 * try {{
 *     {c.ty}.parse({bad});
 * }} catch (error) {{
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }}
 * ```
 */
export class IdentifierError extends Error {{
    /** The rule the value broke. */
    readonly kind: ErrorKind;

    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind) {{
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        this.kind = kind;
    }}
}}

/** The one valid result, shared because it carries no data. */
const VALID: ValidationResult = Object.freeze({{ valid: true }});

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @throws TypeError when `value` is not a string.
 */
function requireString(value: unknown, name: string): string {{
    if (typeof value !== "string") {{
        throw new TypeError(`${{name}}: expected a string, got ${{typeof value}}`);
    }}
    return value;
}}

/**
 * Validates a {c.info['name_en']} ({c.info['country_en']}).
 *
{rs.wrap_doc(rs.md_doc(c.meta['doc'], 'luhnCheckPasses'), ' * ')}
 *
 * The value is first reduced to its {{@link compact}} form; the rules then run in order and the
 * first one broken is returned. The errors this identifier can report, in that order:
 *
{errs}
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @returns `{{ valid: true }}`, or `{{ valid: false, error }}` naming the first rule broken. A
 *   valid value is well formed; it is not proof that the identifier was issued.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate({ex}); // {{ valid: true }}
 * validate({bad}); // {{ valid: false, error: "Characters" }}
 * ```
 */
export function validate(value: string): ValidationResult {{
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({{ valid: false, error }});
}}

/**
 * True when {{@link validate}} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {{@link validate}} when the reason matters.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * isValid({ex}); // true
 * isValid(""); // false
 * ```
 */
export function isValid(value: string): boolean {{
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}}

/**
 * {c.compact_rule}
 *
 * {{@link validate}} calls this first, and {{@link {c.ty}}} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact({ex}); // {ts_str(c.compact_example)}
 * ```
 */
export function compact(value: string): string {{
    return compactUnchecked(requireString(value, "compact"));
}}

/**
 * A {c.info['name_en']} ({c.info['country_en']}) that has passed {{@link validate}}, held in its
 * {{@link compact}} form.
 *
 * The constructor is private: the only ways to make one are {{@link {c.ty}.parse}} and
 * {{@link {c.ty}.tryParse}}, and both validate first, so holding a `{c.ty}` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```ts
 * const id = {c.ty}.parse({ex});
 * id.value; // {ts_str(c.compact_example)}
 * String(id); // {ts_str(c.compact_example)}
 * JSON.stringify({{ id }}); // {ts_str(json.dumps({"id": c.compact_example}, ensure_ascii=False, separators=(",", ":")))}
 * ```
 */
export class {c.ty} {{
    readonly #value: string;

    private constructor(value: string) {{
        this.#value = value;
    }}

    /**
     * Validates the identifier and keeps its {{@link compact}} form.
     *
     * @param value - The identifier as typed or stored.
     * @returns The validated identifier.
     * @throws {{@link IdentifierError}} naming the first rule broken; see {{@link validate}}.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * {c.ty}.parse({ex}).value; // {ts_str(c.compact_example)}
     * ```
     */
    static parse(value: string): {c.ty} {{
        const normalized = compactUnchecked(requireString(value, "{c.ty}.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new {c.ty}(normalized);
    }}

    /**
     * Like {{@link {c.ty}.parse}}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @param value - The identifier as typed or stored.
     * @throws TypeError when `value` is not a string.
     *
     * @example
     * ```ts
     * {c.ty}.tryParse({bad}); // undefined
     * ```
     */
    static tryParse(value: string): {c.ty} | undefined {{
        const normalized = compactUnchecked(requireString(value, "{c.ty}.tryParse"));
        return validateCompact(normalized) === null ? new {c.ty}(normalized) : undefined;
    }}

    /** The identifier in its {{@link compact}} form. */
    get value(): string {{
        return this.#value;
    }}

    /** True when both hold the same identifier (compared in {{@link compact}} form). */
    equals(other: unknown): boolean {{
        return other instanceof {c.ty} && this.#value === other.#value;
    }}

    /** The {{@link compact}} form, without separators. */
    toString(): string {{
        return this.#value;
    }}

    /** The {{@link compact}} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string {{
        return this.#value;
    }}
}}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or null when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

{code}
// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no runtime dependencies.

{helper_code}'''


def index_test(c, tsdef):
    worked = "\n".join(f"    [{ts_str(v)}, {ts_result(r)}]," for v, r in c.examples)
    exported = sorted(set(re.findall(r"^export function (\w+)", tsdef["code"], flags=re.M)))
    imports = ", ".join(["compact", "ERROR_MESSAGES", "IdentifierError", "isValid", "validate", c.ty] + exported)
    extra = tsdef["tests"]
    ex, bad = ts_str(c.example), ts_str(rs.bad_characters_example(c.example))
    return f'''import {{ describe, expect, test }} from "vitest";

import {{ {imports}, type ValidationResult }} from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
{worked}
];

describe("{c.npm}", () => {{
    test("the documented example is valid, and every constructor agrees with validate", () => {{
        expect(validate({ex})).toEqual({{ valid: true }});
        expect(isValid({ex})).toBe(true);
        const id = {c.ty}.parse({ex});
        expect(id.value).toBe(compact({ex}));
        expect(id.value).toBe({ts_str(c.compact_example)});
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect({c.ty}.tryParse({ex})?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals({c.ty}.parse(compact({ex})))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({{}})).toBe(false);
    }});

    test.each(WORKED)("worked example %j", (value, expected) => {{
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {{
            expect({c.ty}.parse(value).value).toBe(compact(value));
        }} else {{
            expect(() => {c.ty}.parse(value)).toThrow(IdentifierError);
            try {{
                {c.ty}.parse(value);
            }} catch (error) {{
                expect((error as IdentifierError).kind).toBe(expected.error);
            }}
            expect({c.ty}.tryParse(value)).toBeUndefined();
        }}
    }});

    test("compact is idempotent, and validating a value or its compact form agrees", () => {{
        for (const [value] of WORKED) {{
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }}
    }});

    test("validation is total: no string throws", () => {{
        const example = [...{ex}];
        for (let i = 0; i < example.length; i++) {{
            for (const replacement of ["é", "€", "𝟘", "\\u0000", "a", "Z", "-", " "]) {{
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }}
        }}
        for (let i = 0; i + 1 < example.length; i++) {{
            for (const replacement of ["é", "ß", "Ñ"]) {{
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }}
        }}
        for (let n = 0; n < 40; n++) {{
            for (const c of ["0", "9", "A", "é", "€", "§"]) {{
                expect(() => validate(c.repeat(n))).not.toThrow();
            }}
        }}
        expect(() => validate("\\ud800" + {ex})).not.toThrow();
    }});

    test("errors name the rule and never echo the input", () => {{
        const result = validate({bad});
        expect(result).toEqual({{ valid: false, error: "Characters" }});
        expect(() => {c.ty}.parse({bad})).toThrow(IdentifierError);
        try {{
            {c.ty}.parse({bad});
        }} catch (error) {{
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }}
        expect({c.ty}.tryParse({bad})).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    }});

    test("a value that is not a string is a programming error", () => {{
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => {c.ty}.parse(undefined as unknown as string)).toThrow(/^{c.ty}\\.parse:/);
        expect(() => {c.ty}.tryParse(undefined as unknown as string)).toThrow(/^{c.ty}\\.tryParse:/);
    }});
}});
{"" if not extra else chr(10) + "describe(" + ts_str(c.npm + ": scheme-specific cases") + ", () => {" + chr(10) + chr(10).join("    " + l if l else "" for l in extra.split(chr(10))) + chr(10) + "});"}
'''


def readme_test(c):
    blocks = []
    for title, names, body in tutorial(c, None):
        indented = "\n".join("        " + l if l else "" for l in body.split("\n"))
        blocks.append(f"    test({ts_str('README: ' + title)}, () => {{\n{indented}\n    }});")
    return f'''// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
import assert from "node:assert/strict";
import {{ describe, test }} from "vitest";

import {{ compact, IdentifierError, isValid, validate, {c.ty}, type ErrorKind }} from "../src/index.js";

describe("README", () => {{
{chr(10).join(blocks)}
}});
'''


# ---------------------------------------------------------------------------------------------
# README.md and spec/index.md

def readme(c):
    i = c.info
    sections = []
    for title, names, body in tutorial(c, None):
        if title == "Quick start":
            continue
        sections.append(f"### {title}\n\n```ts\n{import_line(c, names)}\n\n{body}\n```")
    quick = next(b for t, n, b in tutorial(c, None) if t == "Quick start")
    errs_table = rs.md_table(["Kind", "Meaning for this identifier", "Example input"], [
        [f'`"{e}"`', rs.ERROR_GUIDE[e], rs.code_cell(c.error_example(e)) if c.error_example(e) is not None else "—"]
        for e in c.errors])
    examples_table = rs.md_table(["Input", "Result"], [[rs.code_cell(v), f"`{ts_result(r)}`"] for v, r in c.examples])
    return f'''# {c.npm}

Validate the **{i['name_en']}** of **{i['country_en']}**{rs.native_clause(i)} in TypeScript.

- No runtime dependencies; works in Node.js, Deno, Bun and browsers.
- One function to check a value, one class to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The TypeScript twin of the Rust crate [`{c.crate}`](https://github.com/publicprojects-io/{c.crate}-with-rust): same rules, same results.

## Introduction

{i['description']}

**Where to find it:** {i['where']}

| | |
|---|---|
| Country | {rs.country_display(i)}, ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes, verified by this package" if c.has_check else "none published; format rules only"} |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pnpm add {c.npm}
```

The package is an ES module with type declarations. It needs Node.js 20 or later, or any modern
browser or runtime.

## Quick start

```ts
{import_line(c, "isValid, validate")}

{quick}
```

## Tutorial

{chr(10).join(s + chr(10) for s in sections)}
## Examples

Every row below is a test in this package.

{examples_table}

## Format

{rs.md_doc(c.fmt or c.meta["doc"], 'luhnCheckPasses')}

## Validation rules

{rs.md_doc(c.meta["doc"], 'luhnCheckPasses')}

The rules run in order, and the first one broken is reported:

{errs_table}

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Export | Purpose |
|---|---|
| `validate(value: string): ValidationResult` | Check a value; on failure, name the rule it broke. |
| `isValid(value: string): boolean` | Check a value when only yes or no matters. |
| `compact(value: string): string` | The normalized form that is validated and stored. |
| `{c.ty}` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
| `ErrorKind` | `"Characters" \\| "Length" \\| "Checksum" \\| "Date" \\| "Structure"`. |
| `IdentifierError` | Thrown by `parse`; `kind` names the rule, `message` describes it. |
| `ERROR_MESSAGES` | The description of each `ErrorKind`. |
{("| `luhnCheckPasses(value: string): boolean` | Advisory Luhn check; a failure does not make the value invalid. |" + chr(10)) if "pub fn luhn_check_passes" in c.meta["code"] else ""}

Every function throws a `TypeError` when given something that is not a string: that is a
programming error, not invalid data. Full documentation is in the TSDoc comments in
[src/index.ts](src/index.ts).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the TSDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`
  and the other strictest TypeScript checks.
- **Same as Rust.** Results match the Rust crate `{c.crate}` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. {"The check digit is verified." if c.has_check else "This scheme publishes no check-digit algorithm, so format rules are all that can be checked."}
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pnpm install
pnpm test            # Vitest: unit tests, worked examples and the README examples
pnpm run typecheck   # tsc with the strictest settings
pnpm run build       # emit dist/
```

## References

- [{c.title}]({c.url})
- [Specification](spec/index.md)
- Lily Design System `{c.slug}-input` and `{c.slug}-view` components, whose documented format
  and validator this package follows.

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
'''


def spec(c):
    i = c.info
    order = "\n".join(f'{n}. `"{e}"`: {rs.ERROR_GUIDE[e]}.' for n, e in enumerate(c.errors, 1))
    compact_rows, seen = [], set()
    for v, _ in [(c.example, None)] + c.examples:
        cv = rs.compact_py(c.slug, v)
        if v not in seen and v != cv and "§" not in v:
            seen.add(v)
            compact_rows.append([rs.code_cell(v), rs.code_cell(cv)])
    if not compact_rows:
        compact_rows.append([rs.code_cell(c.example), rs.code_cell(c.compact_example)])
    kinds = rs.md_table(["Kind", "`ERROR_MESSAGES[kind]`", "Reachable in this package"],
                        [[f'`"{n}"`', f"`{t}`", "yes" if n in c.errors else "no"] for n, _, t in rs.ERRORS])
    return f'''# Spec: {i['name_en']} ({i['country_en']}) — TypeScript

- **Package**: `{c.npm}`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `{c.crate}`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `{c.slug}` components and validator; [{c.title}]({c.url})

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | {rs.country_display(i)} |
| ISO 3166 code | `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Check digit | {"yes" if c.has_check else "none published"} |

{i['description']}

Where a person finds it: {i['where']}

## Format

{rs.md_doc(c.fmt or c.meta["doc"], 'luhnCheckPasses')}

## Normalization

### `compact(value: string): string`

- {c.compact_rule}
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
{chr(10).join("| " + " | ".join(r) + " |" for r in compact_rows)}

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{{ valid: true }}`, or `{{ valid: false, error }}` with `error` an `ErrorKind`.
- Rules: {rs.md_doc(c.meta["doc"], 'luhnCheckPasses')}
- The rules are tried in this order and the first broken is returned:

{order}

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{{ valid: true }}` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{{ valid: true }}`, `Err(Error::K)` ↔ `{{ valid: false, error: "K" }}`).

### `isValid(value: string): boolean`

- `isValid(x) === validate(x).valid`.

### `{c.ty}`

- `{c.ty}.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{{ valid: false, error: e }}`; otherwise it holds `compact(x)`.
- `{c.ty}.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it.
- The constructor is private.

### `ErrorKind`, `ERROR_MESSAGES`, `IdentifierError`

{kinds}

`IdentifierError.message === ERROR_MESSAGES[kind]`; neither carries any part of the input.

### Non-string input

Every exported function throws `TypeError` when given a value that is not a string.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

{rs.md_table(["Input", "`validate`"], [[rs.code_cell(v), f"`{ts_result(r)}`"] for v, r in c.examples])}

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string throws, including empty strings, multi-byte characters at any position and
  strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/index.ts`, and the Rust twin's;
3. the TSDoc and the README;
4. the tests, including the worked examples table above.

## References

- [{c.title}]({c.url})
- Lily Design System `{c.slug}-input` and `{c.slug}-view` component documentation.
'''


def package_json(c):
    i = c.info
    return json.dumps({
        "name": c.npm,
        "version": rs.VERSION,
        "description": f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published.",
        "keywords": ["national-identifier", "identity", "validation", "checksum", i["iso"].lower()],
        "homepage": REPOSITORY.format(name=c.pkg) + "#readme",
        "repository": {"type": "git", "url": "git+" + REPOSITORY.format(name=c.pkg) + ".git"},
        "license": rs.LICENSE,
        "author": "Joel Parker Henderson <joel@joelparkerhenderson.com>",
        "type": "module",
        "main": "./dist/index.js",
        "types": "./dist/index.d.ts",
        "exports": {".": {"types": "./dist/index.d.ts", "import": "./dist/index.js"}},
        "files": ["dist", "src", "spec", "README.md", "LICENSE.md", "LICENSES"],
        "sideEffects": False,
        "publishConfig": {"access": "public"},
        "engines": {"node": ">=20"},
        "scripts": {
            "build": "tsc -p tsconfig.build.json",
            "typecheck": "tsc -p tsconfig.json",
            "test": "vitest run",
            "check": "pnpm run typecheck && pnpm test && pnpm run build",
            "prepublishOnly": "pnpm run check",
        },
        "devDependencies": {
            "@types/node": f"^{TYPES_NODE_VERSION}",
            "typescript": f"^{TS_VERSION}",
            "vitest": f"^{VITEST_VERSION}",
        },
    }, indent=2, ensure_ascii=False) + "\n"


TSCONFIG = """{
  "compilerOptions": {
    "target": "ES2022",
    "lib": ["ES2022"],
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "types": ["node"],
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,
    "noImplicitOverride": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noPropertyAccessFromIndexSignature": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "allowUnreachableCode": false,
    "allowUnusedLabels": false,
    "verbatimModuleSyntax": true,
    "isolatedModules": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true,
    "noEmit": true
  },
  "include": ["src", "test"]
}
"""

TSCONFIG_BUILD = """{
  "extends": "./tsconfig.json",
  "compilerOptions": {
    "noEmit": false,
    "rootDir": "src",
    "outDir": "dist",
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true
  },
  "include": ["src"]
}
"""


def main():
    info = rs.load_metadata()
    status = rs.load_status()
    formats = rs.load_formats()
    defs = rs.load_defs()
    vectors = json.loads((rs.HERE / "vectors.json").read_text(encoding="utf-8"))
    helpers, order = rs.load_helpers()
    ts_helpers, ts_order = load_ts_helpers()
    ts_defs = load_ts_defs()
    def_names = rust_def_names()
    only = set(sys.argv[1:])
    missing = sorted({def_names[s] for s in info} - set(ts_defs))
    if missing and not only:
        print(f"warning: no TypeScript def yet for: {', '.join(missing)}", file=sys.stderr)
    count = 0
    for slug in sorted(info):
        name = def_names[slug]
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        if name not in ts_defs or (only and slug not in only and name not in only and crate not in only):
            continue
        row = dict(info[slug], slug=slug)
        ts = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(ts, []) if ts.startswith("validate") else []
        c = rs.Ctx(slug, crate, defs[slug], row, formats.get(rs.pascal(slug)), vec, helpers, order)
        c.pkg = f"{crate}-with-typescript"  # the repository name
        c.npm = f"{NPM_SCOPE}/{c.pkg}"  # the npm package name
        out = ROOT / crate / f"{crate}-typescript"
        for sub in ("src", "test", "spec"):
            (out / sub).mkdir(parents=True, exist_ok=True)
        (out / "package.json").write_text(package_json(c), encoding="utf-8")
        (out / "tsconfig.json").write_text(TSCONFIG, encoding="utf-8")
        (out / "tsconfig.build.json").write_text(TSCONFIG_BUILD, encoding="utf-8")
        (out / ".gitignore").write_text("/node_modules\n/dist\n/pnpm-lock.yaml\n", encoding="utf-8")
        import lang_common as lc
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("typescript"))
        (out / "README.md").write_text(readme(c), encoding="utf-8")
        (out / "spec" / "index.md").write_text(spec(c), encoding="utf-8")
        (out / "src" / "index.ts").write_text(index_ts(c, ts_defs[name], ts_helpers, ts_order), encoding="utf-8")
        (out / "test" / "index.test.ts").write_text(index_test(c, ts_defs[name]), encoding="utf-8")
        (out / "test" / "readme.test.ts").write_text(readme_test(c), encoding="utf-8")
        lc.copy_license(out)
        count += 1
    print(f"generated {count} TypeScript packages")


if __name__ == "__main__":
    main()
