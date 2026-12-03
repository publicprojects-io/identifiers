#!/usr/bin/env python3
"""Generate one self-contained C library per national identifier.

Each library is the C twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/c/defs/*.c (see FORMAT.md). Libraries share no code, and every public
symbol carries the library's prefix, so any number of them can be linked into one program.

Usage: python3 -I generator/c/generate_c.py [slug-or-def-name ...]
Output: <crate>/<crate>-c/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

KIND_UPPER = {k: k.upper() for k in lc.KINDS}
# The internal buffer validate() compacts into; a longer compact form goes to the heap.
STACK_BUFFER = 256
VALUE_CAPACITY = 64


def s(v):
    """A C string literal: printable ASCII as is, other UTF-8 kept as is, controls in octal."""
    out = []
    for ch in v:
        o = ord(ch)
        if ch == '"':
            out.append('\\"')
        elif ch == "\\":
            out.append("\\\\")
        elif ch == "?":
            out.append("\\?")
        elif o == 0:
            raise ValueError("a C string cannot hold a NUL character")
        elif o < 32 or o == 127:
            out.append(f"\\{o:03o}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def doc(text, prefix=" * "):
    return lc.wrap(text.replace("*/", "* /"), prefix)


def rewrap(text, width=100):
    """Wrap every over-long ` * ` comment line, continuation lines indented under the text."""
    out = []
    for line in text.split("\n"):
        m = re.match(r"^(\s*\* )(- |@param \w+ +|@\w+ )?(.*)$", line)
        if len(line) <= width or not m:
            out.append(line)
            continue
        first = m.group(1) + (m.group(2) or "")
        marker = m.group(2) or ""
        cont = m.group(1) + " " * (len(marker) if marker == "- " or marker.startswith("@param") else (4 if marker else 0))
        cur = first
        for word in m.group(3).split():
            if len(cur) + len(word) + 1 > width and cur.strip() not in ("*", first.strip()):
                out.append(cur.rstrip())
                cur = cont
            cur += ("" if cur in (first, cont) else " ") + word
        out.append(cur.rstrip())
    return "\n".join(out)


def bullet(text):
    """A Doxygen list item wrapped to 100 columns, continuation lines indented."""
    wrapped = doc(text, " *   ")
    return " * - " + wrapped[len(" *   "):]


def subst(code, c):
    """Replace the def's generic names (E, E_OK, E_CHARACTERS, ...) by the library's."""
    lib, up = c.lib, c.lib.upper()
    code = re.sub(r"\bE_(OK|CHARACTERS|LENGTH|CHECKSUM|DATE|STRUCTURE)\b", rf"{up}_\1", code)
    out = []
    for line in code.split("\n"):
        stripped = line.lstrip()
        if stripped.startswith(("*", "/*", "//")):
            out.append(line)
            continue
        cut = line.find("//")
        head, tail = (line, "") if cut < 0 else (line[:cut], line[cut:])
        # Leave character and string literals ('E', "E") alone.
        parts = re.split(r"""('(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")""", head)
        head = "".join(x if i % 2 else re.sub(r"\bE\b", f"{lib}_result", x) for i, x in enumerate(parts))
        out.append(head + tail)
    return "\n".join(out)


PUBLIC_RE = re.compile(r"(/\*\*(?:(?!\*/).)*\*/\n)PUBLIC ([^\n(]*?)\b(\w+)\(([^)]*)\)\s*\{", re.S)


def publics(code):
    """[(doc comment, return type, name, parameters)] of the def's PUBLIC functions."""
    return [(m.group(1), m.group(2).strip(), m.group(3), m.group(4)) for m in PUBLIC_RE.finditer(code)]


def rename_publics(text, c, pubs):
    for _, _, name, _ in pubs:
        text = re.sub(rf"(?<![\w]){name}\(", f"{c.lib}_{name}(", text)
    return text.replace("PUBLIC ", "")


def result_name(c, r):
    return f"{c.lib.upper()}_{'OK' if r == 'Ok' else r.upper()}"


# ---------------------------------------------------------------------------------------------
# README snippets: each is a complete fragment (includes and functions) that the test program
# also compiles and runs, so the README cannot drift from the code.

def tutorial(c):
    p, P = c.lib, c.lib.upper()
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    cases = "\n".join(f"    case {P}_{k.upper()}:\n        return {s(rs.USER_MESSAGES[k])};" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", "example_validate", f"""#include <assert.h>
#include "{p}.h"

void example_validate(void) {{
    const char *typed = {ex};
    if ({p}_validate(typed) == {P}_OK) {{
        /* Accept the value. */
    }}
    assert({p}_is_valid(typed));
}}"""),
        ("2. Tell the user what is wrong", "example_message", f"""#include <assert.h>
#include <string.h>
#include "{p}.h"

static const char *message({p}_result result) {{
    switch (result) {{
    case {P}_OK:
        return "";
{cases}
    }}
    return "This number is not valid.";
}}

void example_message(void) {{
    assert(strcmp(message({p}_validate({bad})), {s(rs.USER_MESSAGES['Characters'])}) == 0);
}}"""),
        ("3. Keep the validated value", "example_parse", f"""#include <assert.h>
#include <string.h>
#include "{p}.h"

void example_parse(void) {{
    {p}_value id;
    if ({p}_parse({ex}, &id) == {P}_OK) {{
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, {cex}) == 0);
    }}
}}"""),
        ("4. Normalize before storing", "example_compact", f"""#include <assert.h>
#include <string.h>
#include "{p}.h"

void example_compact(void) {{
    char out[{VALUE_CAPACITY}];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = {p}_compact({ex}, out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, {cex}) == 0);
}}"""),
        ("5. Check many values at once", "example_many", f"""#include <assert.h>
#include "{p}.h"

void example_many(void) {{
    const char *inputs[] = {{{ex}, {bad}, ""}};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {{
        if ({p}_is_valid(inputs[i])) {{
            accepted++;
        }} else {{
            problems++;
        }}
    }}
    assert(accepted == 1 && problems == 2);
}}"""),
        ("6. Describe an invalid value", "example_describe", f"""#include <assert.h>
#include <string.h>
#include "{p}.h"

void example_describe(void) {{
    {p}_result result = {p}_validate({bad});
    assert(result == {P}_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp({p}_describe(result), {s(lc.MESSAGES['Characters'])}) == 0);
}}"""),
    ]


def lang(c, pubs):
    p, P = c.lib, c.lib.upper()
    api_rows = [
        [f"`{p}_result {p}_validate(const char *value)`", f"Check a value: `{P}_OK`, or the kind of the first rule it broke."],
        [f"`bool {p}_is_valid(const char *value)`", "Check a value when only yes or no matters."],
        [f"`size_t {p}_compact(const char *value, char *out, size_t out_size)`",
         "Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`."],
        [f"`{p}_validate_n`, `{p}_is_valid_n`, `{p}_compact_n`", "The same, for a string given by pointer and length (which may hold NUL bytes)."],
        [f"`{p}_result {p}_parse(const char *value, {p}_value *out)`", f"Validate and keep the compact form in a `{p}_value`."],
        [f"`const char *{p}_describe({p}_result result)`", "A short description of the rule, which never contains any part of the input."],
        [f"`{p}_result`", f"`{P}_OK` (0), `{P}_CHARACTERS`, `{P}_LENGTH`, `{P}_CHECKSUM`, `{P}_DATE`, `{P}_STRUCTURE`."],
    ]
    for _, ret, name, params in pubs:
        api_rows.append([f"`{ret} {p}_{name}({params})`", "See its documentation in the header."])
    return {
        "lang": "C",
        "fence": "c",
        "title": c.pkg,
        "install": f"""Copy `include/{p}.h` and `src/{p}.c` into your project, or build the static library:

```sh
make            # build/lib{p}.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```""",
        "requirement": f"The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include \"{p}.h\"`.",
        "quick": f"""#include "{p}.h"

/* A well-formed value passes. */
{p}_validate({s(c.example)}); /* {P}_OK */
{p}_is_valid({s(c.example)}); /* true */

/* A malformed value fails with the rule it broke. */
{p}_validate({s(c.bad)}); /* {P}_CHARACTERS */""",
        "tutorial": [(t, body) for t, _, body in tutorial(c)],
        "result": lambda r: result_name(c, r),
        "kind": lambda k: f"{P}_{k.upper()}",
        "api_rows": api_rows,
        "null_note": (f"Every function is total over NUL-terminated strings, of any length and any bytes, "
                      f"and never reads or writes out of bounds. A `NULL` value is rejected as `{P}_CHARACTERS` "
                      f"(and compacts to the empty string). Every public symbol starts with `{p}_` or `{P}_`, so "
                      f"this library links together with the other libraries of its family. Full documentation is "
                      f"in the Doxygen comments of `include/{p}.h`."),
        "design": [
            "**Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, "
            "and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.",
            f"**No allocation in the common case.** The compact form is built in a {STACK_BUFFER}-byte stack buffer; only a "
            "compact form longer than that (far beyond any identifier) is built on the heap, so even a "
            "very long string gets exactly the Rust crate's answer.",
        ],
        "development": "make test    # unit tests, worked examples, README examples, sanitizer run\nmake clean",
        "doc_word": "Doxygen comments",
        "package_id": c.pkg,
        "source": f"src/{p}.c",
        "advisory_fn": f"{p}_luhn_check_passes",
        "names": {
            "compact_sig": f"size_t {p}_compact(const char *value, char *out, size_t out_size)",
            "null_clause": f"; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included",
            "idempotent": f"compact(compact(x)) == compact(x)",
            "validate_sig": f"{p}_result {p}_validate(const char *value)",
            "valid_means": f"`{P}_OK`",
            "rust_map": f"`Ok(())` ↔ `{P}_OK`, `Err(Error::K)` ↔ `{P}_K`",
        },
        "contract": [
            f"`{p}_validate` returns `{P}_OK` (zero) or exactly one of the five error kinds; `NULL` gives `{P}_CHARACTERS`.",
            f"`{p}_is_valid(x)` is true exactly when `{p}_validate(x)` is `{P}_OK`.",
            f"`{p}_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).",
            f"`{p}_parse(x, &v)` returns what `{p}_validate(x)` returns; on `{P}_OK`, `v.compact` holds the compact form, otherwise the empty string.",
            f"`{p}_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.",
        ],
    }


# ---------------------------------------------------------------------------------------------
# include/<lib>.h

def header(c, pubs):
    p, P = c.lib, c.lib.upper()
    i = c.info
    errs = "\n".join(bullet(f"{P}_{k.upper()}: {rs.ERROR_GUIDE[k]}.") for k in c.errors)
    consts = []
    for n, (k, _, _) in enumerate(rs.ERRORS, 1):
        consts.append(f"    /**\n{doc(k + ': ' + lc.kind_doc(k, c.errors), '     * ')}\n     */\n    {P}_{k.upper()} = {n},")
    extras = "\n\n".join(f"{d}{ret} {p}_{name}({params});" for d, ret, name, params in pubs)
    return f'''/**
 * @file {p}.h
 * @brief Validate the {i['name_en']} of {i['country_en']} ({i['name']}).
 *
{doc(i['description'])}
 *
{doc(rs.md_doc(c.meta['doc'], f"{p}_luhn_check_passes"))}
 *
 * The rules are tried in order and the first one broken is reported:
 *
{errs}
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
{doc(f"This library is the C twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md.")}
 */
#ifndef {P}_H
#define {P}_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {{
#endif

/**
{doc(f"The result of validation: {P}_OK, or why the identifier failed (which rule it broke).")}
 *
{doc(f"The error kinds are the same in every identifier library of this family, and match the Rust crates' Error variants. Describe one with {p}_describe(); the description never contains any part of the input, so it is safe to log.")}
 */
typedef enum {p}_result {{
    /** Every rule passes: the value is well formed. */
    {P}_OK = 0,
{chr(10).join(consts)}
}} {p}_result;

/**
{doc(f"The size of {p}_value::compact: longer than the compact form of any valid value.")}
 */
#define {P}_VALUE_CAPACITY {VALUE_CAPACITY}

/**
{doc(f"A {i['name_en']} ({i['country_en']}) that has passed {p}_validate(), held in its compact form. Make one with {p}_parse(); two spellings of one identifier give equal compact strings (compare them with strcmp).")}
 */
typedef struct {p}_value {{
    /** The compact form, NUL-terminated. */
    char compact[{P}_VALUE_CAPACITY];
}} {p}_value;

/**
{doc(f"Validates a {i['name_en']} ({i['country_en']}). The value is first reduced to its compact form (see {p}_compact()); the rules then run in order and the first one broken is returned. A passing value is well formed; it is not proof that the identifier was issued.")}
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              {P}_CHARACTERS.
 * @return {P}_OK when every rule passes, otherwise the kind of the first rule broken.
 */
{p}_result {p}_validate(const char *value);

/**
 * True when {p}_validate() returns {P}_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool {p}_is_valid(const char *value);

/**
 * As {p}_validate(), for a string given by its bytes and length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as {P}_CHARACTERS.
 * @param length The number of bytes.
 */
{p}_result {p}_validate_n(const char *value, size_t length);

/**
 * True when {p}_validate_n() returns {P}_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool {p}_is_valid_n(const char *value, size_t length);

/**
{doc("Writes the form that is validated and stored. " + c.compact_rule + " It never fails: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once.")}
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t {p}_compact(const char *value, char *out, size_t out_size);

/**
 * As {p}_compact(), for a string given by its bytes and length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t {p}_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as {p}_validate() does and, when it is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as {P}_CHARACTERS).
 * @param out   Receives the compact form when the result is {P}_OK, and the empty string
 *              otherwise; NULL is rejected as {P}_CHARACTERS.
 * @return The same result as {p}_validate().
 */
{p}_result {p}_parse(const char *value, {p}_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for {P}_OK). It never contains any part of the input.
 *
 * @param result A {p}_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *{p}_describe({p}_result result);
{chr(10) + extras + chr(10) if extras else ""}
#ifdef __cplusplus
}}
#endif

#endif /* {P}_H */
'''


# ---------------------------------------------------------------------------------------------
# src/<lib>.c

def source(c, cdef, helpers, order, pubs):
    p, P = c.lib, c.lib.upper()
    code = cdef["code"]
    if not re.search(r"^static size_t compact_unchecked\(", code, flags=re.M):
        code += ("\n/* Removes separators; see the public compact function. */\n"
                 "static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {\n"
                 "    return strip_separators(value, length, out, out_size);\n}\n")
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    code = rename_publics(code, c, pubs)
    describe = "\n".join(f"    case {P}_{k.upper()}:\n        return {s(t)};" for k, _, t in rs.ERRORS)
    return subst(f'''/*
 * {p}.c: the {c.info['name_en']} ({c.info['country_en']}) validator.
 *
 * The C twin of the Rust crate {c.crate}; the public API is documented in include/{p}.h and
 * the contract in spec/index.md. Every helper here is static: the only visible symbols are the
 * {p}_ functions declared in the header.
 */
#include "{p}.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* The size of the stack buffer validation compacts into. A longer compact form (far longer
 * than any identifier) is built on the heap, so that the answer is the Rust crate's for every
 * input, however long. */
#define COMPACT_STACK_BUFFER {STACK_BUFFER}

/* ---------------------------------------------------------------------------------------------
 * Private helpers. Each identifier library carries its own copy of the helpers it uses, so the
 * libraries share no code and have no dependencies. */

{helper_code.rstrip()}

/* ---------------------------------------------------------------------------------------------
 * The compact form, built into a caller's buffer. */

static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size);

/* The compact form of value (length bytes) as a NUL-terminated string of *len bytes: in buf
 * (buf_size bytes) when it fits, otherwise in a new heap block that the caller frees. NULL only
 * when that heap allocation fails. */
static char *compact_view(const char *value, size_t length, char *buf, size_t buf_size, size_t *len) {{
    size_t n = compact_unchecked(value, length, buf, buf_size);
    *len = n;
    if (n < buf_size) {{
        buf[n] = '\\0';
        return buf;
    }}
    char *heap = malloc(n + 1);
    if (heap == NULL) {{
        return NULL;
    }}
    (void)compact_unchecked(value, length, heap, n + 1);
    heap[n] = '\\0';
    return heap;
}}

/* ---------------------------------------------------------------------------------------------
 * The validator. It receives the compact form (s, n bytes; s[n] is NUL) and applies the
 * scheme's rules in order, returning the first rule broken, or E_OK when every rule passes. It
 * returns exactly what the Rust crate's validator returns for the same input. */

{code.rstrip()}

/* ---------------------------------------------------------------------------------------------
 * The public API. */

{p}_result {p}_validate(const char *value) {{
    if (value == NULL) {{
        return {P}_CHARACTERS;
    }}
    return {p}_validate_n(value, strlen(value));
}}

{p}_result {p}_validate_n(const char *value, size_t length) {{
    if (value == NULL) {{
        return {P}_CHARACTERS;
    }}
    /* Separators are removed first, then the identifier's own rules run on what remains. */
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {{
        /* Only a compact form of COMPACT_STACK_BUFFER bytes or more reaches the heap, and no
         * identifier is that long. */
        return {P}_LENGTH;
    }}
    {p}_result result = validate_compact(s, n);
    if (s != buf) {{
        free(s);
    }}
    return result;
}}

bool {p}_is_valid(const char *value) {{
    return {p}_validate(value) == {P}_OK;
}}

bool {p}_is_valid_n(const char *value, size_t length) {{
    return {p}_validate_n(value, length) == {P}_OK;
}}

size_t {p}_compact(const char *value, char *out, size_t out_size) {{
    return {p}_compact_n(value, value == NULL ? 0 : strlen(value), out, out_size);
}}

size_t {p}_compact_n(const char *value, size_t length, char *out, size_t out_size) {{
    if (out == NULL) {{
        out_size = 0;
    }}
    size_t n = value == NULL ? 0 : compact_unchecked(value, length, out, out_size);
    if (out_size > 0) {{
        out[n < out_size ? n : out_size - 1] = '\\0';
    }}
    return n;
}}

{p}_result {p}_parse(const char *value, {p}_value *out) {{
    if (out == NULL) {{
        return {P}_CHARACTERS;
    }}
    out->compact[0] = '\\0';
    {p}_result result = {p}_validate(value);
    if (result != {P}_OK) {{
        return result;
    }}
    if ({p}_compact(value, out->compact, sizeof out->compact) >= sizeof out->compact) {{
        /* Unreachable: no valid compact form is that long. */
        out->compact[0] = '\\0';
        return {P}_LENGTH;
    }}
    return {P}_OK;
}}

const char *{p}_describe({p}_result result) {{
    switch (result) {{
    case {P}_OK:
        return "valid";
{describe}
    }}
    return "unknown result";
}}
''', c)


# ---------------------------------------------------------------------------------------------
# tests/test_<lib>.c

def tests(c, cdef, pubs):
    p, P = c.lib, c.lib.upper()
    worked = "\n".join(f"    {{{s(v)}, {result_name(c, r)}}}," for v, r in c.examples)
    extra = rename_publics(cdef["tests"], c, pubs)
    extra = re.sub(r"(?<![\w])(validate_n|is_valid_n|compact_n)\(", rf"{p}_\1(", extra)
    extra_names = re.findall(r"^static void (test_\w+)\(void\)", extra, flags=re.M)
    tut = tutorial(c)
    snippets = "\n\n".join(f"/* README: {t} */\n{body}" for t, _, body in tut)
    calls = "\n".join(f"    {name}();" for _, name, _ in tut)
    extra_calls = "\n".join(f"    {n}();" for n in extra_names)
    names = ", ".join(f'"{k}"' for k in ["Ok"] + lc.KINDS)
    return subst(f'''/*
 * Tests for {p}: worked examples, compaction, totality, the README examples and the scheme's own
 * cases. A plain C program with no framework: it prints every failed check and exits non-zero.
 */
#undef NDEBUG
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "{p}.h"

static int failures = 0;

static void check_at(bool ok, const char *what, int line) {{
    if (!ok) {{
        fprintf(stderr, "line %d: check failed: %s\\n", line, what);
        failures++;
    }}
}}

/* CHECK(condition) records a failure, with its line, when the condition is false. */
#define CHECK(condition) check_at((condition), #condition, __LINE__)

static const char *const result_names[] = {{{names}}};

static const char *name_of({p}_result result) {{
    return (unsigned)result < 6 ? result_names[result] : "?";
}}

static void expect_at(const char *value, {p}_result want, int line) {{
    {p}_result got = {p}_validate(value);
    if (got != want) {{
        fprintf(stderr, "line %d: validate(\\"%s\\") = %s, want %s\\n", line, value, name_of(got), name_of(want));
        failures++;
    }}
}}

/* expect(value, want) asserts the result of validation for one value. */
#define expect(value, want) expect_at((value), (want), __LINE__)

static void expect_compact_at(const char *value, const char *want, int line) {{
    char out[1024];
    size_t n = {p}_compact(value, out, sizeof out);
    if (n != strlen(want) || strcmp(out, want) != 0) {{
        fprintf(stderr, "line %d: compact(\\"%s\\") = \\"%s\\", want \\"%s\\"\\n", line, value, out, want);
        failures++;
    }}
}}

/* expect_compact(value, want) asserts the compact form of one value. */
#define expect_compact(value, want) expect_compact_at((value), (want), __LINE__)

/* Every worked example in spec/index.md, with its documented result. */
static const struct {{
    const char *value;
    {p}_result want;
}} worked[] = {{
{worked}
}};

#define WORKED_COUNT (sizeof worked / sizeof worked[0])

static void test_example_is_valid_and_every_constructor_agrees(void) {{
    expect({s(c.example)}, {P}_OK);
    CHECK({p}_is_valid({s(c.example)}));
    {p}_value id;
    CHECK({p}_parse({s(c.example)}, &id) == {P}_OK);
    CHECK(strcmp(id.compact, {s(c.compact_example)}) == 0);
    {p}_value again;
    CHECK({p}_parse(id.compact, &again) == {P}_OK);
    CHECK(strcmp(id.compact, again.compact) == 0);
    CHECK({p}_parse({s(c.example)}, NULL) == {P}_CHARACTERS);
    CHECK({p}_parse(NULL, NULL) == {P}_CHARACTERS);
    CHECK({p}_parse(NULL, &again) == {P}_CHARACTERS && again.compact[0] == '\\0');
}}

static void test_worked_examples(void) {{
    for (size_t i = 0; i < WORKED_COUNT; i++) {{
        const char *value = worked[i].value;
        {p}_result want = worked[i].want;
        expect(value, want);
        CHECK({p}_is_valid(value) == (want == {P}_OK));
        {p}_value id;
        CHECK({p}_parse(value, &id) == want);
        if (want == {P}_OK) {{
            char out[1024];
            {p}_compact(value, out, sizeof out);
            CHECK(strcmp(id.compact, out) == 0);
        }} else {{
            CHECK(id.compact[0] == '\\0');
        }}
    }}
}}

static void test_compact_is_idempotent(void) {{
    expect_compact({s(c.example)}, {s(c.compact_example)});
    for (size_t i = 0; i < WORKED_COUNT; i++) {{
        char once[1024];
        char twice[1024];
        {p}_compact(worked[i].value, once, sizeof once);
        {p}_compact(once, twice, sizeof twice);
        CHECK(strcmp(once, twice) == 0);
        expect(once, worked[i].want);
    }}
}}

static void test_compact_behaves_like_snprintf(void) {{
    for (size_t i = 0; i < WORKED_COUNT; i++) {{
        const char *value = worked[i].value;
        char full[1024];
        size_t n = {p}_compact(value, full, sizeof full);
        CHECK(n == strlen(full));
        CHECK({p}_compact(value, NULL, 0) == n);
        for (size_t size = 1; size <= n + 2; size++) {{
            char out[1040];
            memset(out, '#', sizeof out);
            CHECK({p}_compact(value, out, size) == n);
            size_t kept = n < size ? n : size - 1;
            CHECK(strncmp(out, full, kept) == 0 && out[kept] == '\\0');
            CHECK(out[size] == '#');
        }}
    }}
    char out[4] = "###";
    CHECK({p}_compact(NULL, out, sizeof out) == 0 && out[0] == '\\0');
    CHECK({p}_compact({s(c.example)}, NULL, 8) == strlen({s(c.compact_example)}));
    CHECK({p}_compact_n({s(c.example)}, strlen({s(c.example)}), NULL, 8) == strlen({s(c.compact_example)}));
    CHECK({p}_validate(NULL) == {P}_CHARACTERS && !{p}_is_valid(NULL));
}}

/* Validates and compacts one value; the results must be in range and agree with each other. */
static void exercise(const char *value) {{
    {p}_result result = {p}_validate(value);
    CHECK((unsigned)result <= (unsigned){P}_STRUCTURE);
    CHECK({p}_is_valid(value) == (result == {P}_OK));
    char small[8];
    size_t n = {p}_compact(value, small, sizeof small);
    char *full = malloc(n + 1);
    CHECK(full != NULL);
    if (full != NULL) {{
        CHECK({p}_compact(value, full, n + 1) == n && strlen(full) <= n);
        CHECK({p}_validate(full) == result);
        free(full);
    }}
}}

static void test_validation_is_total(void) {{
    static const char *const singles[] = {{"\\xc3\\xa9", "\\xe2\\x82\\xac", "\\xf0\\x9d\\x9f\\x98", "\\001", "a", "Z", "-", " "}};
    static const char *const doubles[] = {{"\\xc3\\xa9", "\\xc3\\x9f", "\\xc3\\x91", "\\xf0\\x9d\\x9f\\x98"}};
    const char *example = {s(c.example)};
    size_t n = strlen(example);
    char buf[512];
    /* Replace each character (code point) of the example, and each pair, by multi-byte ones. */
    for (size_t i = 0; i < n;) {{
        size_t len = 1;
        while (i + len < n && ((unsigned char)example[i + len] & 0xC0u) == 0x80u) {{
            len++;
        }}
        for (size_t k = 0; k < sizeof singles / sizeof singles[0]; k++) {{
            snprintf(buf, sizeof buf, "%.*s%s%s", (int)i, example, singles[k], example + i + len);
            exercise(buf);
        }}
        size_t next = i + len;
        if (next < n) {{
            size_t len2 = 1;
            while (next + len2 < n && ((unsigned char)example[next + len2] & 0xC0u) == 0x80u) {{
                len2++;
            }}
            for (size_t k = 0; k < sizeof doubles / sizeof doubles[0]; k++) {{
                snprintf(buf, sizeof buf, "%.*s%s%s", (int)i, example, doubles[k], example + next + len2);
                exercise(buf);
            }}
        }}
        i = next;
    }}
    /* Repeated characters of every length up to 40. */
    static const char *const fills[] = {{"0", "9", "A", "\\xc3\\xa9", "\\xe2\\x82\\xac", "\\xc2\\xa7"}};
    for (size_t k = 0; k < sizeof fills / sizeof fills[0]; k++) {{
        buf[0] = '\\0';
        for (size_t count = 0; count < 40; count++) {{
            exercise(buf);
            strcat(buf, fills[k]);
        }}
    }}
    /* Very long strings, with and without separators: the heap path of validation. */
    static const char *const units[] = {{"0", "1-", "A ", "\\xc3\\xa9", {s(c.compact_example)}}};
    for (size_t k = 0; k < sizeof units / sizeof units[0]; k++) {{
        size_t unit = strlen(units[k]);
        size_t total = 300000 / unit * unit;
        char *big = malloc(total + 1);
        CHECK(big != NULL);
        if (big == NULL) {{
            continue;
        }}
        for (size_t at = 0; at < total; at += unit) {{
            memcpy(big + at, units[k], unit);
        }}
        big[total] = '\\0';
        exercise(big);
        free(big);
    }}
    /* A NUL byte inside a string given with its length. */
    {p}_result nul_res = {p}_validate_n({s(c.compact_example)} "\\0", {len(c.compact_example.encode()) + 1});
    CHECK(nul_res != {P}_OK && (unsigned)nul_res <= (unsigned){P}_STRUCTURE);
    CHECK(!{p}_is_valid_n({s(c.compact_example)} "\\0", {len(c.compact_example.encode()) + 1}));
    CHECK({p}_validate_n(NULL, 0) == {P}_CHARACTERS && !{p}_is_valid_n(NULL, 0));
    CHECK({p}_validate_n({s(c.example)}, strlen({s(c.example)})) == {P}_OK);
    CHECK({p}_is_valid_n({s(c.example)}, strlen({s(c.example)})));
    char nul_out[8];
    CHECK({p}_compact_n("\\0", 1, nul_out, sizeof nul_out) == 1 && nul_out[0] == '\\0');
    /* Invalid UTF-8 is a string too. */
    exercise("\\xff\\xfe");
    exercise("\\x80");
    exercise("");
}}

static void test_errors_name_the_rule_and_never_echo_the_input(void) {{
    CHECK({p}_validate({s(c.bad)}) == {P}_CHARACTERS);
    const char *text = {p}_describe({p}_validate({s(c.bad)}));
    CHECK(strcmp(text, {s(lc.MESSAGES['Characters'])}) == 0);
    CHECK(strstr(text, "\\xc2\\xa7") == NULL);
    CHECK(strcmp({p}_describe({P}_CHECKSUM), "the check digit or check letter does not match") == 0);
    CHECK(strcmp({p}_describe({P}_OK), "valid") == 0);
    CHECK(strcmp({p}_describe(({p}_result)99), "unknown result") == 0);
    CHECK({P}_OK == 0 && {P}_CHARACTERS == 1 && {P}_LENGTH == 2 && {P}_CHECKSUM == 3 && {P}_DATE == 4 && {P}_STRUCTURE == 5);
}}

/* ---------------------------------------------------------------------------------------------
 * The README's code examples, compiled and run here so that the README cannot drift from the
 * code. Generated from the same snippets as the README. */

{snippets}
{"" if not extra else chr(10) + "/* ---------------------------------------------------------------------------------------------" + chr(10) + " * Scheme-specific cases, ported from the Rust crate's tests. */" + chr(10) + chr(10) + extra + chr(10)}
int main(void) {{
    test_example_is_valid_and_every_constructor_agrees();
    test_worked_examples();
    test_compact_is_idempotent();
    test_compact_behaves_like_snprintf();
    test_validation_is_total();
    test_errors_name_the_rule_and_never_echo_the_input();
{calls}
{extra_calls}
    if (failures != 0) {{
        fprintf(stderr, "{p}: %d check(s) failed\\n", failures);
        return EXIT_FAILURE;
    }}
    printf("{p}: all tests passed\\n");
    return EXIT_SUCCESS;
}}
''', c)


def makefile(c):
    p = c.lib
    return f'''# Build and test {p}. Targets: all (build/lib{p}.a), test, clean.

LIB := {p}
BUILD := build
WARNINGS := -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion
CFLAGS ?= -O2
ALL_CFLAGS := -std=c11 $(WARNINGS) $(CFLAGS) -Iinclude
SANITIZE := -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer

.PHONY: all test clean

all: $(BUILD)/lib$(LIB).a

$(BUILD):
\tmkdir -p $(BUILD)

$(BUILD)/$(LIB).o: src/$(LIB).c include/$(LIB).h | $(BUILD)
\t$(CC) $(ALL_CFLAGS) -c src/$(LIB).c -o $@

$(BUILD)/lib$(LIB).a: $(BUILD)/$(LIB).o
\t$(AR) rcs $@ $^

$(BUILD)/test_$(LIB): tests/test_$(LIB).c $(BUILD)/lib$(LIB).a
\t$(CC) $(ALL_CFLAGS) tests/test_$(LIB).c $(BUILD)/lib$(LIB).a -o $@

$(BUILD)/test_$(LIB)_sanitized: tests/test_$(LIB).c src/$(LIB).c include/$(LIB).h | $(BUILD)
\t$(CC) -std=c11 $(WARNINGS) $(SANITIZE) -Iinclude src/$(LIB).c tests/test_$(LIB).c -o $@

test: $(BUILD)/test_$(LIB) $(BUILD)/test_$(LIB)_sanitized
\t./$(BUILD)/test_$(LIB)
\t./$(BUILD)/test_$(LIB)_sanitized

clean:
\trm -rf $(BUILD)
'''


def cmakelists(c):
    p = c.lib
    return f'''# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project({p} LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library({p} STATIC src/{p}.c)
target_include_directories({p} PUBLIC ${{CMAKE_CURRENT_SOURCE_DIR}}/include)
if(NOT MSVC)
  target_compile_options({p} PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_{p} tests/test_{p}.c)
  target_link_libraries(test_{p} PRIVATE {p})
  if(NOT MSVC)
    target_compile_options(test_{p} PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_{p} COMMAND test_{p})
endif()
'''


def main():
    defs = lc.load_sections(HERE / "defs", "c")
    helpers, order = lc.load_helpers(HERE / "helpers.c")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-c"
        out = lc.package_dir(c.crate, "c")
        pubs = publics(defs[name]["code"])
        L = lang(c, pubs)
        lc.write(out / "include" / f"{c.lib}.h", rewrap(header(c, pubs)))
        lc.write(out / "src" / f"{c.lib}.c", rewrap(source(c, defs[name], helpers, order, pubs)))
        lc.write(out / "tests" / f"test_{c.lib}.c", tests(c, defs[name], pubs))
        lc.write(out / "Makefile", makefile(c))
        lc.write(out / "CMakeLists.txt", cmakelists(c))
        lc.write(out / ".gitignore", "build/\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("c"))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} C packages")


if __name__ == "__main__":
    main()
