#!/usr/bin/env python3
"""Generate one self-contained vanilla JavaScript package per national identifier.

Each package is the JavaScript twin of the Rust crate of the same identifier: the same rules,
the same error kinds, the same worked examples. Names, documentation and examples come from the
Rust definitions through generate.py (see lang_common.py); only the validator code and any extra
tests come from generator/javascript/defs/*.js (see FORMAT.md). Packages share no code.

A package is plain ES module JavaScript with JSDoc types and no build step: src/index.js, its
hand-written declarations src/index.d.ts, and tests that use only node:test and node:assert. It
has no dependencies at all, not even development ones.

Usage: python3 -I generator/javascript/generate_javascript.py [slug-or-def-name ...]
Output: <crate>/<crate>-javascript/
"""

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

NPM_SCOPE = "@publicprojects"
NODE_VERSION = "20"


def s(v):
    """A JavaScript string literal (JSON escaping, non-ASCII kept as is)."""
    return json.dumps(v, ensure_ascii=False)


def result(r):
    return "{ valid: true }" if r == "Ok" else f'{{ valid: false, error: "{r}" }}'


def jsdoc(markdown, indent=""):
    """Markdown as a /** ... */ block, prose wrapped at 100 columns."""
    body = rs.doc_lines(markdown, indent + " * ")
    return f"{indent}/**\n{body}\n{indent} */"


def indent(text, n):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


# ---------------------------------------------------------------------------------------------
# Snippets shared by the README and test/readme.test.js, so the README cannot drift.
# Each is (title, imported names, body, needs the ErrorKind typedef).

def tutorial(c):
    ex, bad = s(c.example), s(c.bad)
    msgs = "\n".join(f'        case "{k}":\n            return {s(rs.USER_MESSAGES[k])};' for k in lc.KINDS)
    return [
        ("Quick start", "isValid, validate", f"""// A well-formed value passes.
assert.deepEqual(validate({ex}), {{ valid: true }});
assert.equal(isValid({ex}), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate({bad}), {{ valid: false, error: "Characters" }});""", False),
        ("1. Validate what the user typed", "validate", f"""const typed = {ex};
const result = validate(typed);
if (result.valid) {{
    // Accept the value.
}}
assert.equal(result.valid, true);""", False),
        ("2. Tell the user what is wrong", "validate", f"""/**
 * @param {{ErrorKind}} error
 * @returns {{string}}
 */
function message(error) {{
    switch (error) {{
{msgs}
    }}
}}

const result = validate({bad});
assert.equal(result.valid ? "" : message(result.error), {s(rs.USER_MESSAGES["Characters"])});""", True),
        ("3. Keep the validated value", c.ty, f"""/**
 * @param {{{c.ty}}} id
 * @returns {{string}}
 */
function record(id) {{
    return `stored ${{id.value.length}} characters`;
}}

const id = {c.ty}.parse({ex});
assert.equal(id.value, {s(c.compact_example)});
assert.equal(record(id), "stored {len(c.compact_example)} characters");""", False),
        ("4. Normalize before storing", "compact", f"""assert.equal(compact({ex}), {s(c.compact_example)});""", False),
        ("5. Check many values at once", "isValid, validate", f"""const inputs = [{ex}, {bad}, ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, [{ex}]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);""", False),
        ("6. Catch an invalid value", f"{c.ty}, IdentifierError", f"""try {{
    {c.ty}.parse({bad});
    assert.fail("expected an IdentifierError");
}} catch (error) {{
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}}
assert.equal({c.ty}.tryParse({bad}), undefined);""", False),
    ]


def readme_code(c, names, body, typedef):
    head = f'import assert from "node:assert/strict";\nimport {{ {names} }} from "{c.npm}";'
    if typedef:
        head += f'\n\n/** @typedef {{import("{c.npm}").ErrorKind}} ErrorKind */'
    return f"{head}\n\n{body}"


def lang(c):
    ty = c.ty
    snippets = tutorial(c)
    quick = next(b for t, _, b, _ in snippets if t == "Quick start")
    return {
        "lang": "JavaScript",
        "fence": "js",
        "title": c.npm,
        "install": f"```sh\npnpm add {c.npm}\n```",
        "requirement": f"The package is a plain ES module with JSDoc types and TypeScript declarations, and no build "
                       f"step. It needs Node.js {NODE_VERSION} or later, or any modern browser, Deno or Bun.",
        "quick": readme_code(c, "isValid, validate", quick, False),
        "tutorial": [(t, readme_code(c, n, b, td)) for t, n, b, td in snippets if t != "Quick start"],
        "result": result,
        "kind": lambda k: f'"{k}"',
        "api_rows": [
            ["`validate(value)`", "Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke."],
            ["`isValid(value)`", "Check a string when only yes or no matters."],
            ["`compact(value)`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`."],
            ["`ErrorKind`", "`\"Characters\" \\| \"Length\" \\| \"Checksum\" \\| \"Date\" \\| \"Structure\"` (a JSDoc and TypeScript type)."],
            ["`IdentifierError`", "Thrown by `parse`; `kind` names the rule, `message` describes it."],
            ["`ERROR_MESSAGES`", "The description of each `ErrorKind`."],
        ] + ([["`luhnCheckPasses(value)`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "luhnCheckPasses",
        "null_note": "Every exported function throws a `TypeError` when given something that is not a string: that is a "
                     "programming error, not invalid data. Full documentation is in the JSDoc comments in "
                     "[src/index.js](src/index.js); [src/index.d.ts](src/index.d.ts) declares the same API for TypeScript.",
        "design": [
            "**Vanilla.** Plain JavaScript, no build step, no dependencies of any kind; the tests use only "
            "`node:test` and `node:assert`.",
            "**Typed.** JSDoc types throughout, checked with `tsc --checkJs --strict`, and hand-written "
            "TypeScript declarations that the tests are type-checked against.",
            "**UTF-16 aware.** Character tests match ASCII only, as the Rust crate's byte tests do.",
        ],
        "development": "pnpm test   # node --test: unit tests, worked examples and the README examples",
        "doc_word": "JSDoc",
        "package_id": c.npm,
        "source": "src/index.js",
        "names": {
            "compact_sig": "compact(value: string): string",
            "null_clause": "; throws `TypeError` only for a non-string",
            "idempotent": "compact(compact(x)) === compact(x)",
            "validate_sig": "validate(value: string): ValidationResult",
            "valid_means": "`{ valid: true }`",
            "rust_map": "`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: \"K\" }`",
        },
        "contract": [
            "`validate` returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`; "
            "`validate(x)` deep-equals `validate(compact(x))`.",
            "`isValid(x) === validate(x).valid`.",
            f"`{ty}.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is "
            f"`{{ valid: false, error: e }}`; otherwise it holds `compact(x)`. `{ty}.tryParse(x)` returns "
            "`undefined` exactly when `parse` would throw `IdentifierError`.",
            "`value`, `toString()` and `toJSON()` give the compact form; `equals` compares it. The "
            "constructor is private.",
            "`IdentifierError.message === ERROR_MESSAGES[kind]`.",
            "Every exported function throws `TypeError` when given a value that is not a string.",
        ],
    }


# ---------------------------------------------------------------------------------------------
# src/index.js and src/index.d.ts

def module_doc(c, tag):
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

```js
import {{ validate, {c.ty} }} from "{c.npm}";

validate({s(c.example)}); // {{ valid: true }}
{c.ty}.parse({s(c.example)}).value; // {s(c.compact_example)}
```

This package is the JavaScript twin of the Rust crate `{c.crate}`: same rules, same error
kinds, same worked examples. The contract is in `spec/index.md`.

{tag}""")


VALIDATE_COMPACT_DOC = """/**
 * The scheme's rules, applied in order to the compact form: the first rule broken, or `null`
 * when every rule passes. Returns exactly what the Rust crate's `validate_compact` returns.
 *
 * @param {string} s
 * @returns {ErrorKind | null}
 */
"""

COMPACT_UNCHECKED_DOC = """/**
 * The compact form that is validated and stored; the same result as the Rust crate's `compact`.
 *
 * @param {string} value
 * @returns {string}
 */
"""


def add_doc(code, signature, doc):
    """Put the standard doc block before `signature` unless a doc block already precedes it."""
    return re.sub(rf"(?<!\*/\n)^{re.escape(signature)}", lambda m: doc + m.group(0), code, flags=re.M)


def validator_code(jsdef):
    code = jsdef["code"]
    if re.search(r"^function compact\(", code, flags=re.M):
        code = re.sub(r"\bcompact\(", "compactUnchecked(", code)
    else:
        code += ("\n/**\n * Separators removed; see the exported `compact`.\n *\n * @param {string} value\n"
                 " * @returns {string}\n */\nfunction compactUnchecked(value) {\n    return stripSeparators(value);\n}\n")
    code = add_doc(code, "function validateCompact(s) {", VALIDATE_COMPACT_DOC)
    code = add_doc(code, "function compactUnchecked(value) {", COMPACT_UNCHECKED_DOC)
    return code


def exported_extras(code):
    """(name, JSDoc block, [(param, type)], return type) for each `export function` of a def."""
    out = []
    for m in re.finditer(r"(/\*\*(?:(?!\*/).)*?\*/)\nexport function (\w+)\(", code, flags=re.S):
        doc, name = m.group(1), m.group(2)
        params = re.findall(r"@param \{([^}]*)\} (\w+)", doc)
        ret = re.search(r"@returns \{([^}]*)\}", doc)
        if not ret:
            raise SystemExit(f"export function {name} needs @param and @returns JSDoc tags")
        out.append((name, doc, [(p, t) for t, p in params], ret.group(1)))
    return out


def index_js(c, jsdef, helpers, order):
    ty = c.ty
    code = validator_code(jsdef)
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(f' * - `"{e}"`: {rs.ERROR_GUIDE[e]}.' for e in c.errors)
    reach = "\n".join(f' * - `"{k}"`: {"reported for " + rs.ERROR_GUIDE[k] if k in c.errors else "never reported by this identifier"}.' for k in lc.KINDS)
    messages = "\n".join(f"    {k}: {s(t)}," for k, _, t in rs.ERRORS)
    ex, bad = s(c.example), s(c.bad)
    return f'''{module_doc(c, "@module")}

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 *
{reach}
 *
 * @typedef {{"Characters" | "Length" | "Checksum" | "Date" | "Structure"}} ErrorKind
 */

/**
 * The result of {{@link validate}}: valid, or invalid with the first rule broken.
 *
 * @typedef {{{{ readonly valid: true }} | {{ readonly valid: false; readonly error: ErrorKind }}}} ValidationResult
 */

/**
 * A short lower-case description of each {{@link ErrorKind}}, the same text as the Rust crate's
 * `Display`. Suitable for a log line or as the basis of a user-facing message; it never contains
 * any part of the input.
 *
 * @example
 * ```js
 * ERROR_MESSAGES.Checksum; // "the check digit or check letter does not match"
 * ```
 *
 * @type {{Readonly<Record<ErrorKind, string>>}}
 */
export const ERROR_MESSAGES = Object.freeze({{
{messages}
}});

/**
 * Thrown by {{@link {ty}.parse}} for a value that {{@link validate}} rejects. Its `kind` names
 * the rule broken and its `message` is {{@link ERROR_MESSAGES}}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 *
 * @example
 * ```js
 * try {{
 *     {ty}.parse({bad});
 * }} catch (error) {{
 *     if (error instanceof IdentifierError) error.kind; // "Characters"
 * }}
 * ```
 */
export class IdentifierError extends Error {{
    /**
     * @param {{ErrorKind}} kind - The rule the value broke.
     */
    constructor(kind) {{
        super(ERROR_MESSAGES[kind]);
        this.name = "IdentifierError";
        /**
         * The rule the value broke.
         *
         * @readonly
         * @type {{ErrorKind}}
         */
        this.kind = kind;
    }}
}}

/**
 * The one valid result, shared because it carries no data.
 *
 * @type {{ValidationResult}}
 */
const VALID = Object.freeze({{ valid: true }});

/**
 * A value that is not a string is a programming error, not invalid data, so it throws.
 *
 * @param {{unknown}} value - The argument to check.
 * @param {{string}} name - The function name, for the error message.
 * @returns {{string}} The value, now known to be a string.
 * @throws {{TypeError}} when `value` is not a string.
 */
function requireString(value, name) {{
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
 * @example
 * ```js
 * validate({ex}); // {{ valid: true }}
 * validate({bad}); // {{ valid: false, error: "Characters" }}
 * ```
 *
 * @param {{string}} value - The identifier as typed or stored, with or without separators.
 * @returns {{ValidationResult}} `{{ valid: true }}`, or `{{ valid: false, error }}` naming the first
 *   rule broken. A valid value is well formed; it is not proof that the identifier was issued.
 * @throws {{TypeError}} when `value` is not a string.
 */
export function validate(value) {{
    // Separators are removed first, then the identifier's own rules run on what remains.
    const error = validateCompact(compactUnchecked(requireString(value, "validate")));
    return error === null ? VALID : Object.freeze({{ valid: false, error }});
}}

/**
 * True when {{@link validate}} accepts the identifier. Use it where only a yes or no is needed,
 * such as filtering a list; use {{@link validate}} when the reason matters.
 *
 * @example
 * ```js
 * isValid({ex}); // true
 * isValid(""); // false
 * ```
 *
 * @param {{string}} value - The identifier as typed or stored.
 * @returns {{boolean}} Whether the identifier is well formed.
 * @throws {{TypeError}} when `value` is not a string.
 */
export function isValid(value) {{
    return validateCompact(compactUnchecked(requireString(value, "isValid"))) === null;
}}

/**
{rs.wrap_doc(c.compact_rule, ' * ')}
 *
 * {{@link validate}} calls this first, and {{@link {ty}}} stores its result. It never fails on
 * a string: validation, not normalization, decides whether a value is acceptable. Applying it
 * twice gives the same result as applying it once.
 *
 * @example
 * ```js
 * compact({ex}); // {s(c.compact_example)}
 * ```
 *
 * @param {{string}} value - The identifier as typed or stored.
 * @returns {{string}} The compact form.
 * @throws {{TypeError}} when `value` is not a string.
 */
export function compact(value) {{
    return compactUnchecked(requireString(value, "compact"));
}}

/** Proves that a call to the {{@link {ty}}} constructor comes from this module. */
const CONSTRUCT = Symbol("{ty}");

/**
 * A {c.info['name_en']} ({c.info['country_en']}) that has passed {{@link validate}}, held in its
 * {{@link compact}} form.
 *
 * The constructor is private: the only ways to make one are {{@link {ty}.parse}} and
 * {{@link {ty}.tryParse}}, and both validate first, so holding a `{ty}` proves the value
 * is well formed. Two spellings of one identifier give equal values.
 *
 * @example
 * ```js
 * const id = {ty}.parse({ex});
 * id.value; // {s(c.compact_example)}
 * String(id); // {s(c.compact_example)}
 * JSON.stringify({{ id }}); // {s(json.dumps({"id": c.compact_example}, ensure_ascii=False, separators=(",", ":")))}
 * ```
 */
export class {ty} {{
    /** @type {{string}} */
    #value;

    /**
     * Private: use {{@link {ty}.parse}} or {{@link {ty}.tryParse}}.
     *
     * @private
     * @param {{symbol}} token - The module's private construction token.
     * @param {{string}} value - The compact form of a valid identifier.
     * @throws {{TypeError}} when called from outside this module.
     */
    constructor(token, value) {{
        if (token !== CONSTRUCT) {{
            throw new TypeError("{ty}: use {ty}.parse or {ty}.tryParse");
        }}
        this.#value = value;
    }}

    /**
     * Validates the identifier and keeps its {{@link compact}} form.
     *
     * @example
     * ```js
     * {ty}.parse({ex}).value; // {s(c.compact_example)}
     * ```
     *
     * @param {{string}} value - The identifier as typed or stored.
     * @returns {{{ty}}} The validated identifier.
     * @throws {{IdentifierError}} naming the first rule broken; see {{@link validate}}.
     * @throws {{TypeError}} when `value` is not a string.
     */
    static parse(value) {{
        const normalized = compactUnchecked(requireString(value, "{ty}.parse"));
        const error = validateCompact(normalized);
        if (error !== null) throw new IdentifierError(error);
        return new {ty}(CONSTRUCT, normalized);
    }}

    /**
     * Like {{@link {ty}.parse}}, but returns `undefined` instead of throwing for an invalid
     * value.
     *
     * @example
     * ```js
     * {ty}.tryParse({bad}); // undefined
     * ```
     *
     * @param {{string}} value - The identifier as typed or stored.
     * @returns {{{ty} | undefined}} The validated identifier, or `undefined` when it is invalid.
     * @throws {{TypeError}} when `value` is not a string.
     */
    static tryParse(value) {{
        const normalized = compactUnchecked(requireString(value, "{ty}.tryParse"));
        return validateCompact(normalized) === null ? new {ty}(CONSTRUCT, normalized) : undefined;
    }}

    /**
     * The identifier in its {{@link compact}} form.
     *
     * @returns {{string}}
     */
    get value() {{
        return this.#value;
    }}

    /**
     * True when both hold the same identifier (compared in {{@link compact}} form).
     *
     * @param {{unknown}} other - The identifier to compare with.
     * @returns {{boolean}}
     */
    equals(other) {{
        return other instanceof {ty} && this.#value === other.#value;
    }}

    /**
     * The {{@link compact}} form, without separators.
     *
     * @returns {{string}}
     */
    toString() {{
        return this.#value;
    }}

    /**
     * The {{@link compact}} form, so `JSON.stringify` writes the identifier as a string.
     *
     * @returns {{string}}
     */
    toJSON() {{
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
// packages share no code and have no dependencies.

{helper_code}'''


def index_d_ts(c, jsdef):
    ty = c.ty
    ex, bad = s(c.example), s(c.bad)
    messages = "\n".join(f"    readonly {k}: {s(t)};" for k, _, t in rs.ERRORS)
    extras = []
    for name, doc, params, ret in exported_extras(jsdef["code"]):
        doc = re.sub(r"@param \{[^}]*\} ", "@param ", doc)
        doc = re.sub(r"@throws \{([^}]*)\} ", r"@throws \1 ", doc)
        doc = re.sub(r"\n \* @returns \{[^}]*\}", "\n * @returns", doc)
        sig = ", ".join(f"{p}: {t}" for p, t in params)
        extras.append(f"{doc}\nexport declare function {name}({sig}): {ret};\n")
    return f'''{module_doc(c, "@packageDocumentation")}

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {{@link validate}}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | {{ readonly valid: true }}
    | {{ readonly valid: false; readonly error: ErrorKind }};

/**
 * A short lower-case description of each {{@link ErrorKind}}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {{
{messages}
}};

/**
 * Thrown by {{@link {ty}.parse}} for a value that {{@link validate}} rejects. Its `kind` names
 * the rule broken and its `message` is {{@link ERROR_MESSAGES}}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {{
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}}

/**
 * Validates a {c.info['name_en']} ({c.info['country_en']}): `{{ valid: true }}`, or
 * `{{ valid: false, error }}` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate({ex}); // {{ valid: true }}
 * validate({bad}); // {{ valid: false, error: "Characters" }}
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {{@link validate}} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
{rs.wrap_doc(c.compact_rule, ' * ')}
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact({ex}); // {s(c.compact_example)}
 * ```
 */
export declare function compact(value: string): string;

/**
 * A {c.info['name_en']} ({c.info['country_en']}) that has passed {{@link validate}}, held in its
 * {{@link compact}} form. Make one with {{@link {ty}.parse}} or {{@link {ty}.tryParse}}.
 */
export declare class {ty} {{
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {{@link compact}} form.
     *
     * @throws {{@link IdentifierError}} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): {ty};
    /**
     * Like {{@link {ty}.parse}}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): {ty} | undefined;
    /** The identifier in its {{@link compact}} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {{@link compact}} form). */
    equals(other: unknown): boolean;
    /** The {{@link compact}} form, without separators. */
    toString(): string;
    /** The {{@link compact}} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}}
{"" if not extras else chr(10) + chr(10).join(extras)}'''


# ---------------------------------------------------------------------------------------------
# Tests

def index_test(c, jsdef):
    ty = c.ty
    worked = "\n".join(f"    [{s(v)}, {result(r)}]," for v, r in c.examples)
    extras = [name for name, _, _, _ in exported_extras(jsdef["code"])]
    imports = ", ".join(sorted(["compact", "ERROR_MESSAGES", "IdentifierError", "isValid", "validate", ty] + extras, key=str.lower))
    extra = jsdef["tests"]
    ex, bad = s(c.example), s(c.bad)
    return f'''import assert from "node:assert/strict";
import {{ describe, test }} from "node:test";

import {{ {imports} }} from "../src/index.js";

/** @typedef {{import("../src/index.js").ValidationResult}} ValidationResult */

/**
 * Every worked example in spec/index.md, with its documented result.
 *
 * @type {{ReadonlyArray<readonly [string, ValidationResult]>}}
 */
const WORKED = [
{worked}
];

describe("{c.npm}", () => {{
    test("the documented example is valid, and every constructor agrees with validate", () => {{
        assert.deepEqual(validate({ex}), {{ valid: true }});
        assert.equal(isValid({ex}), true);
        const id = {ty}.parse({ex});
        assert.equal(id.value, compact({ex}));
        assert.equal(id.value, {s(c.compact_example)});
        assert.equal(String(id), id.value);
        assert.equal(JSON.parse(JSON.stringify(id)), id.value);
        assert.equal({ty}.tryParse({ex})?.equals(id), true);
        assert.equal({ty}.parse(compact({ex})).equals(id), true);
        assert.equal(id.equals(null), false);
        assert.equal(id.equals(undefined), false);
        assert.equal(id.equals(id.value), false);
        assert.equal(id.equals({{}}), false);
    }});

    for (const [value, expected] of WORKED) {{
        test(`worked example ${{JSON.stringify(value)}}`, () => {{
            assert.deepEqual(validate(value), expected);
            assert.equal(isValid(value), expected.valid);
            if (expected.valid) {{
                assert.equal({ty}.parse(value).value, compact(value));
            }} else {{
                assert.throws(() => {ty}.parse(value), {{ name: "IdentifierError", kind: expected.error }});
                assert.equal({ty}.tryParse(value), undefined);
            }}
        }});
    }}

    test("compact is idempotent, and validating a value or its compact form agrees", () => {{
        for (const [value] of WORKED) {{
            const once = compact(value);
            assert.equal(compact(once), once);
            assert.deepEqual(validate(once), validate(value));
        }}
    }});

    test("validation is total: no string throws", () => {{
        const example = [...{ex}];
        for (let i = 0; i < example.length; i++) {{
            for (const replacement of ["é", "€", "𝟘", "\\u0000", "a", "Z", "-", " "]) {{
                const chars = [...example];
                chars[i] = replacement;
                assert.doesNotThrow(() => validate(chars.join("")));
                assert.doesNotThrow(() => compact(chars.join("")));
            }}
        }}
        for (let i = 0; i + 1 < example.length; i++) {{
            for (const replacement of ["é", "ß", "Ñ", "𝟘"]) {{
                const chars = [...example];
                chars.splice(i, 2, replacement);
                assert.doesNotThrow(() => validate(chars.join("")));
            }}
        }}
        for (let n = 0; n < 40; n++) {{
            for (const c of ["0", "9", "A", "é", "€", "§"]) {{
                assert.doesNotThrow(() => validate(c.repeat(n)));
            }}
        }}
        // A lone surrogate is a JavaScript string too.
        assert.doesNotThrow(() => validate("\\ud800" + {ex}));
    }});

    test("errors name the rule and never echo the input", () => {{
        assert.deepEqual(validate({bad}), {{ valid: false, error: "Characters" }});
        assert.throws(() => {ty}.parse({bad}), IdentifierError);
        try {{
            {ty}.parse({bad});
            assert.fail("expected an IdentifierError");
        }} catch (error) {{
            assert.ok(error instanceof IdentifierError);
            assert.equal(error.kind, "Characters");
            assert.equal(error.message, ERROR_MESSAGES.Characters);
            assert.equal(error.message.includes("§"), false);
        }}
        assert.equal({ty}.tryParse({bad}), undefined);
        assert.equal(ERROR_MESSAGES.Checksum, "the check digit or check letter does not match");
        assert.equal(Object.isFrozen(ERROR_MESSAGES), true);
    }});

    test("a value that is not a string is a programming error", () => {{
        // @ts-expect-error: a number is not a string.
        assert.throws(() => validate(42), {{ name: "TypeError", message: /^validate:/ }});
        // @ts-expect-error: a number is not a string.
        assert.throws(() => isValid(42), {{ name: "TypeError", message: /^isValid:/ }});
        // @ts-expect-error: null is not a string.
        assert.throws(() => compact(null), {{ name: "TypeError", message: /^compact:/ }});
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => {ty}.parse(undefined), {{ name: "TypeError", message: /^{ty}\\.parse:/ }});
        // @ts-expect-error: undefined is not a string.
        assert.throws(() => {ty}.tryParse(undefined), {{ name: "TypeError", message: /^{ty}\\.tryParse:/ }});
    }});

    test("the constructor is private", () => {{
        // @ts-expect-error: the constructor is private.
        assert.throws(() => new {ty}(Symbol("{ty}"), {ex}), TypeError);
    }});
}});
{"" if not extra else chr(10) + "describe(" + s(c.npm + ": scheme-specific cases") + ", () => {" + chr(10) + indent(extra, 4) + chr(10) + "});" + chr(10)}'''


def readme_test(c):
    blocks = []
    for title, _, body, _ in tutorial(c):
        blocks.append(f"    test({s('README: ' + title)}, () => {{\n{indent(body, 8)}\n    }});")
    return f'''// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
import assert from "node:assert/strict";
import {{ describe, test }} from "node:test";

import {{ compact, IdentifierError, isValid, validate, {c.ty} }} from "../src/index.js";

/** @typedef {{import("../src/index.js").ErrorKind}} ErrorKind */

describe("README", () => {{
{chr(10).join(blocks)}
}});
'''


def package_json(c):
    i = c.info
    return json.dumps({
        "name": c.npm,
        "version": rs.VERSION,
        "description": f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published. Vanilla JavaScript, no dependencies.",
        "keywords": ["national-identifier", "identity", "validation", "checksum", "javascript", i["iso"].lower()],
        "homepage": lc.REPOSITORY.format(name=c.pkg) + "#readme",
        "repository": {"type": "git", "url": "git+" + lc.REPOSITORY.format(name=c.pkg) + ".git"},
        "license": rs.LICENSE,
        "author": f"{lc.AUTHOR} <{lc.AUTHOR_EMAIL}>",
        "type": "module",
        "main": "./src/index.js",
        "types": "./src/index.d.ts",
        "exports": {".": {"types": "./src/index.d.ts", "default": "./src/index.js"}},
        "files": ["src", "spec", "README.md", "LICENSE.md", "LICENSES"],
        "sideEffects": False,
        "publishConfig": {"access": "public"},
        "engines": {"node": f">={NODE_VERSION}"},
        "scripts": {"test": "node --test"},
    }, indent=2, ensure_ascii=False) + "\n"


def main():
    defs = lc.load_sections(HERE / "defs", "js")
    helpers, order = lc.load_helpers(HERE / "helpers.js")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-javascript"
        c.npm = f"{NPM_SCOPE}/{c.pkg}"
        out = lc.package_dir(c.crate, "javascript")
        L = lang(c)
        lc.write(out / "package.json", package_json(c))
        lc.write(out / "src" / "index.js", index_js(c, defs[name], helpers, order))
        lc.write(out / "src" / "index.d.ts", index_d_ts(c, defs[name]))
        lc.write(out / "test" / "index.test.js", index_test(c, defs[name]))
        lc.write(out / "test" / "readme.test.js", readme_test(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", "/node_modules\n/pnpm-lock.yaml\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("javascript"))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} JavaScript packages")


if __name__ == "__main__":
    main()
