#!/usr/bin/env python3
"""Generate one self-contained Go module per national identifier.

Each module is the Go twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/go/defs/*.go (see FORMAT.md). Modules share no code.

Usage: python3 -I generator/go/generate_go.py [slug-or-def-name ...]
Output: <crate>/<crate>-go/
"""

import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

GO_VERSION = "1.22"
MODULE = "github.com/publicprojects-io/{name}"


def s(v):
    return lc.readable_str(v)


def indent_tabs(text, n=1):
    pad = "\t" * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def comment(text, prefix="// "):
    return lc.wrap(text, prefix)


def tutorial(c):
    """(title, example function name, body, expected output)."""
    ty, p = c.ty, c.lib
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    msgs = "\n".join(f"\tcase errors.Is(err, {p}.{k}):\n\t\treturn {s(rs.USER_MESSAGES[k])}" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", "Example_validate", f"""typed := {ex}
if err := {p}.Validate(typed); err == nil {{
	// Accept the value.
	fmt.Println("accepted")
}}""", "accepted"),
        ("2. Tell the user what is wrong", "Example_message", f"""message := func(err error) string {{
	switch {{
{msgs}
	}}
	return "This number is not valid."
}}

fmt.Println(message({p}.Validate({bad})))""", rs.USER_MESSAGES["Characters"]),
        ("3. Keep the validated value", "Example_parse", f"""id, err := {p}.Parse({ex})
if err != nil {{
	panic(err)
}}
fmt.Println(id)
fmt.Printf("stored %d characters\\n", {"len(id.String())" if c.compact_example.isascii() else "len([]rune(id.String()))"})""", f"{c.compact_example}\nstored {len(c.compact_example)} characters"),
        ("4. Normalize before storing", "Example_compact", f"""fmt.Println({p}.Compact({ex}))""", c.compact_example),
        ("5. Check many values at once", "Example_many", f"""inputs := []string{{{ex}, {bad}, ""}}
var accepted []string
problems := 0
for _, value := range inputs {{
	if {p}.IsValid(value) {{
		accepted = append(accepted, value)
	}} else {{
		problems++
	}}
}}
fmt.Println(len(accepted), problems)""", "1 2"),
        ("6. Catch an invalid value", "Example_errors", f"""_, err := {p}.Parse({bad})
var kind {p}.ErrorKind
fmt.Println(errors.As(err, &kind), kind == {p}.Characters)
fmt.Println(err)""", f"true true\n{lc.MESSAGES['Characters']}"),
    ]


def readme_snippet(c, body, output):
    imports = '\t"errors"\n\t"fmt"\n\n' if "errors." in body else '\t"fmt"\n\n'
    out = "\n".join("\t// " + l for l in output.split("\n"))
    return f'''package main

import (
{imports}	{c.lib} "{MODULE.format(name=c.pkg)}"
)

func main() {{
{indent_tabs(body)}
	// Output:
{out}
}}'''


def lang(c):
    ty, p = c.ty, c.lib
    mod = MODULE.format(name=c.pkg)
    return {
        "lang": "Go",
        "fence": "go",
        "title": c.pkg,
        "install": f"```sh\ngo get {mod}\n```",
        "requirement": f"The module needs Go {GO_VERSION} or later. Import it as `{p} \"{mod}\"`.",
        "quick": f"""// A well-formed value passes.
{p}.Validate({s(c.example)}) // nil
{p}.IsValid({s(c.example)}) // true

// A malformed value fails with the rule it broke.
errors.Is({p}.Validate({s(c.bad)}), {p}.Characters) // true""",
        "tutorial": [(t, readme_snippet(c, b, o)) for t, _, b, o in tutorial(c)],
        "result": lambda r: "nil" if r == "Ok" else f"{p}.{r}",
        "kind": lambda k: k,
        "api_rows": [
            ["`Validate(value string) error`", "Check a value; on failure, return the `ErrorKind` of the rule it broke."],
            ["`IsValid(value string) bool`", "Check a value when only yes or no matters."],
            ["`Compact(value string) string`", "The normalized form that is validated and stored."],
            [f"`{ty}`", f"A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`."],
            ["`ErrorKind`", "`Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work."],
        ] + ([["`LuhnCheckPasses(value string) bool`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "LuhnCheckPasses",
        "null_note": "Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).",
        "design": [
            "**Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.",
        ],
        "development": "go test ./...   # unit tests, worked examples and the README examples\ngo vet ./...",
        "doc_word": "Go doc comments",
        "package_id": mod,
        "source": f"{p}.go",
        "names": {
            "compact_sig": "Compact(value string) string",
            "null_clause": "; never panics",
            "idempotent": "Compact(Compact(x)) == Compact(x)",
            "validate_sig": "Validate(value string) error",
            "valid_means": "`nil`",
            "rust_map": "`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`",
        },
        "contract": [
            "`Validate` returns either `nil` or an `ErrorKind` value.",
            "`IsValid(x)` is true exactly when `Validate(x)` is nil.",
            f"`Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `{ty}` holding `Compact(x)`.",
            f"`{ty}.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.",
            f"The zero `{ty}` holds an empty string and was never validated.",
        ],
    }


def source(c, gdef, helpers, order):
    ty, p = c.ty, c.lib
    i = c.info
    code = gdef["code"]
    if not re.search(r"^func compactUnchecked\(", code, flags=re.M):
        code += "\n// compactUnchecked removes separators; see Compact.\nfunc compactUnchecked(value string) string {\n\treturn stripSeparators(value)\n}\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(f"//   - {k}: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    consts = []
    for n, (k, _, t) in enumerate(rs.ERRORS, 1):
        consts.append(f"{comment(k + ': ' + lc.kind_doc(k, c.errors), chr(9) + '// ')}\n\t{k}" + (" ErrorKind = iota" if n == 1 else ""))
    messages = "\n".join(f"\tcase {k}:\n\t\treturn {s(t)}" for k, _, t in rs.ERRORS)
    names = "\n".join(f"\tcase {k}:\n\t\treturn {s(k)}" for k, _, _ in rs.ERRORS)
    return f'''{comment(f"Package {p} validates the {i['name_en']} of {i['country_en']} ({i['name']}).")}
//
{comment(i['description'])}
//
{comment(rs.md_doc(c.meta['doc'], 'LuhnCheckPasses'))}
//
// The rules are tried in order and the first one broken is reported:
//
{errs}
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
{comment(f"This module is the Go twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md.")}
package {p}

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
{(chr(10) + chr(10)).join(consts)}
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {{
	switch k {{
{messages}
	}}
	return "unknown error kind"
}}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {{
	switch k {{
{names}
	}}
	return "ErrorKind(?)"
}}

{comment(f"Validate validates a {i['name_en']} ({i['country_en']}). The value is first reduced to its Compact form; the rules then run in order and the first one broken is returned as an ErrorKind. It returns nil when every rule passes. A passing value is well formed; it is not proof that the identifier was issued.")}
func Validate(value string) error {{
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {{
		return k
	}}
	return nil
}}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {{
	return Validate(value) == nil
}}

{comment("Compact returns the form that is validated and stored. " + c.compact_rule + " It never fails: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once.")}
func Compact(value string) string {{
	return compactUnchecked(value)
}}

{comment(f"{ty} is a {i['name_en']} ({i['country_en']}) that has passed Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give equal values. The zero value holds an empty string and was never validated.")}
type {ty} struct {{
	value string
}}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) ({ty}, error) {{
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {{
		return {ty}{{}}, k
	}}
	return {ty}{{value: normalized}}, nil
}}

// String returns the Compact form, without separators.
func (id {ty}) String() string {{
	return id.value
}}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id {ty}) MarshalText() ([]byte, error) {{
	return []byte(id.value), nil
}}

// UnmarshalText validates the text as Parse does.
func (id *{ty}) UnmarshalText(text []byte) error {{
	parsed, err := Parse(string(text))
	if err != nil {{
		return err
	}}
	*id = parsed
	return nil
}}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

{code.rstrip()}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

{helper_code.rstrip()}
'''


def tests(c, gdef):
    ty, p = c.ty, c.lib
    worked = "\n".join(f"\t{{{s(v)}, {('none' if r == 'Ok' else r)}}}," for v, r in c.examples)
    extra = gdef["tests"]
    ex, bad = s(c.example), s(c.bad)
    return f'''package {p}

import (
	"encoding/json"
	"errors"
	"strings"
	"testing"
)

// worked holds every worked example in spec/index.md, with its documented result (none when
// valid).
var worked = []struct {{
	value string
	want  ErrorKind
}}{{
{worked}
}}

// expect asserts the result of Validate for one value; want none means valid.
func expect(t *testing.T, value string, want ErrorKind) {{
	t.Helper()
	err := Validate(value)
	if want == none {{
		if err != nil {{
			t.Errorf("Validate(%q) = %v, want nil", value, err)
		}}
		return
	}}
	if !errors.Is(err, want) {{
		t.Errorf("Validate(%q) = %v, want %v", value, err, want)
	}}
}}

func TestExampleIsValidAndEveryConstructorAgrees(t *testing.T) {{
	expect(t, {ex}, none)
	if !IsValid({ex}) {{
		t.Fatal("IsValid(example) = false")
	}}
	id, err := Parse({ex})
	if err != nil {{
		t.Fatal(err)
	}}
	if id.String() != Compact({ex}) || id.String() != {s(c.compact_example)} {{
		t.Errorf("Parse(example) = %q", id.String())
	}}
	again, _ := Parse(Compact({ex}))
	if id != again {{
		t.Error("two spellings of one identifier differ")
	}}
	data, err := json.Marshal(id)
	if err != nil || string(data) != {s(chr(34) + c.compact_example + chr(34))} {{
		t.Errorf("json.Marshal = %s, %v", data, err)
	}}
	var decoded {ty}
	if err := json.Unmarshal(data, &decoded); err != nil || decoded != id {{
		t.Errorf("json.Unmarshal = %v, %v", decoded, err)
	}}
	var badDecoded {ty}
	if err := json.Unmarshal([]byte({s(chr(34) + c.bad + chr(34))}), &badDecoded); !errors.Is(err, Characters) {{
		t.Errorf("json.Unmarshal(bad) = %v, want Characters", err)
	}}
	if err := json.Unmarshal([]byte("123"), &badDecoded); err == nil {{
		t.Error("json.Unmarshal(123) unexpectedly succeeded")
	}}
}}

func TestWorkedExamples(t *testing.T) {{
	for _, w := range worked {{
		expect(t, w.value, w.want)
		if IsValid(w.value) != (w.want == none) {{
			t.Errorf("IsValid(%q) disagrees with Validate", w.value)
		}}
		id, err := Parse(w.value)
		if w.want == none {{
			if err != nil || id.String() != Compact(w.value) {{
				t.Errorf("Parse(%q) = %v, %v", w.value, id, err)
			}}
		}} else if !errors.Is(err, w.want) {{
			t.Errorf("Parse(%q) error = %v, want %v", w.value, err, w.want)
		}}
	}}
}}

func TestCompactIsIdempotent(t *testing.T) {{
	for _, w := range worked {{
		once := Compact(w.value)
		if Compact(once) != once {{
			t.Errorf("Compact is not idempotent for %q", w.value)
		}}
		expect(t, once, w.want)
	}}
}}

func TestValidationIsTotal(t *testing.T) {{
	chars := []rune({ex})
	for i := range chars {{
		for _, r := range []rune{{'é', '€', '𝟘', 0, 'a', 'Z', '-', ' '}} {{
			copied := append([]rune(nil), chars...)
			copied[i] = r
			_ = Validate(string(copied))
			_ = Compact(string(copied))
		}}
	}}
	for i := 0; i+1 < len(chars); i++ {{
		for _, r := range []rune{{'é', 'ß', 'Ñ', '𝟘'}} {{
			value := string(chars[:i]) + string(r) + string(chars[i+2:])
			_ = Validate(value)
		}}
	}}
	for n := 0; n < 40; n++ {{
		for _, c := range []string{{"0", "9", "A", "é", "€", "§"}} {{
			_ = Validate(strings.Repeat(c, n))
		}}
	}}
	// Overlong UTF-8, surrogates, sub-digit bytes, and invalid UTF-8 are strings too.
	for _, edge := range []string{{"\\xff\\xfe", "\\xc0\\xa0", "\\xed\\xa0\\x80", "\\x00\\x01\\x1f\\xff"}} {{
		_ = Validate(edge)
		_ = Compact(edge)
	}}
}}

func TestErrorsNameTheRuleAndNeverEchoTheInput(t *testing.T) {{
	err := Validate({bad})
	var kind ErrorKind
	if !errors.As(err, &kind) || kind != Characters {{
		t.Fatalf("Validate(bad) = %v", err)
	}}
	if err.Error() != {s(lc.MESSAGES['Characters'])} || strings.Contains(err.Error(), "§") {{
		t.Errorf("message = %q", err.Error())
	}}
	if Checksum.Error() != "the check digit or check letter does not match" {{
		t.Errorf("Checksum.Error() = %q", Checksum.Error())
	}}
	for i, k := range []ErrorKind{{Characters, Length, Checksum, Date, Structure}} {{
		if int(k) != i || k.String() == "ErrorKind(?)" {{
			t.Errorf("kind %d = %v", i, k)
		}}
	}}
}}
{"" if not extra else chr(10) + "// Scheme-specific cases, ported from the Rust crate's tests." + chr(10) + chr(10) + extra + chr(10)}'''


def example_tests(c):
    blocks = []
    for title, name, body, output in tutorial(c):
        out = "\n".join("\t// " + l for l in output.split("\n"))
        body = body.replace(f"{c.lib}.", "")
        blocks.append(f"// README: {title}\nfunc {name}() {{\n{indent_tabs(body)}\n\t// Output:\n{out}\n}}")
    uses_errors = any("errors." in b for _, _, b, _ in tutorial(c))
    imports = '\t"errors"\n\t"fmt"\n' if uses_errors else '\t"fmt"\n'
    return f'''// The README's code examples, run as Go examples (with checked output) so that the README
// cannot drift from the code. Generated from the same snippets as the README.
package {c.lib}

import (
{imports})

{(chr(10) + chr(10)).join(blocks)}
'''


def main():
    defs = lc.load_sections(HERE / "defs", "go")
    helpers, order = lc.load_helpers(HERE / "helpers.go")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-go"
        out = lc.package_dir(c.crate, "go")
        L = lang(c)
        lc.write(out / "go.mod", f"module {MODULE.format(name=c.pkg)}\n\ngo {GO_VERSION}\n")
        lc.write(out / f"{c.lib}.go", source(c, defs[name], helpers, order))
        lc.write(out / f"{c.lib}_test.go", tests(c, defs[name]))
        lc.write(out / "example_test.go", example_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("go"))
        lc.copy_license(out)
        subprocess.run(["gofmt", "-w", str(out)], check=True)
        count += 1
    print(f"generated {count} Go modules")


if __name__ == "__main__":
    main()
