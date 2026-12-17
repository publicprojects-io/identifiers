#!/usr/bin/env python3
"""Generate one self-contained Mix project per national identifier.

Each project is the Elixir twin of the Rust crate of the same identifier: the same rules, the
same error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/elixir/defs/*.ex (see FORMAT.md). Projects share no code.

Usage: python3 -I generator/elixir/generate_elixir.py [slug-or-def-name ...]
Output: <crate>/<crate>-elixir/
"""

import re
import shutil
import subprocess
import textwrap
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

ELIXIR_REQUIREMENT = "~> 1.15"
NAMESPACE = "PublicProjects"


# ---------------------------------------------------------------------------------------------
# Def and helper files use Elixir comments: "# ==== name", "# TESTS", "# ---- name: deps".

def load_sections(directory):
    out = {}
    for path in rs.def_files("elixir.ex"):
        for section in re.split(r"^# ==== ", path.read_text(encoding="utf-8"), flags=re.M)[1:]:
            name, body = section.split("\n", 1)
            code, _, tests = body.partition("# TESTS\n")
            out[name.strip()] = {"code": code.strip() + "\n", "tests": tests.strip()}
    return out


def load_helpers(path):
    helpers, order = {}, []
    text = Path(path).read_text(encoding="utf-8")
    for section in re.split(r"^# ---- ", text, flags=re.M)[1:]:
        header, body = section.split("\n", 1)
        name, _, deps = header.partition(":")
        helpers[name.strip()] = (deps.split(), body.strip() + "\n")
        order.append(name.strip())
    return helpers, order


def strip_comments(code):
    # Remove "#" comments, but not "#{" interpolation or a "?#" character literal.
    return "\n".join(re.sub(r"(?<!\?)#(?!\{).*$", "", line) for line in code.split("\n"))


def used_helper_code(code, helpers, order):
    code_nc = strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"\b{n}\(", code_nc)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    return [helpers[n][1] for n in order if n in used]


# ---------------------------------------------------------------------------------------------

def s(v):
    """An Elixir string literal; non-ASCII kept as is."""
    out = []
    for i, ch in enumerate(v):
        o = ord(ch)
        if ch == '"':
            out.append('\\"')
        elif ch == "\\":
            out.append("\\\\")
        elif ch == "#" and v[i + 1:i + 2] == "{":
            out.append("\\#")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif o < 32 or o == 127:
            out.append(f"\\u{{{o:x}}}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def atom(kind):
    return ":" + kind.lower()


def result(r):
    return ":ok" if r == "Ok" else f"{{:error, {atom(r)}}}"


def wrap(text, prefix="", width=96):
    """Word-wrap each paragraph of text; bullet items ("* ...") get a hanging indent."""
    out = []
    for para in text.split("\n\n"):
        lines = []
        for line in para.split("\n"):
            if line.startswith("    ") or line.startswith("##") or not line.strip():
                lines.append(prefix + line)
                continue
            hang = "  " if line.lstrip().startswith("* ") else ""
            lead = line[: len(line) - len(line.lstrip())]
            lines += textwrap.wrap(line.strip(), width, initial_indent=prefix + lead,
                                   subsequent_indent=prefix + lead + hang,
                                   break_long_words=False, break_on_hyphens=False)
        out.append("\n".join(lines))
    return "\n\n".join(out)


def mod(c):
    return f"{NAMESPACE}.{c.ty}"


def tutorial(c):
    """(title, iex session) pairs; the README shows them and the tests run them."""
    ty, m = c.ty, mod(c)
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    arms = "\n".join(f"...>   {{:error, {atom(k)}}} -> {s(rs.USER_MESSAGES[k])}" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""iex> alias {m}
iex> typed = {ex}
iex> {ty}.validate(typed)
:ok
iex> {ty}.valid?(typed)
true"""),
        ("2. Tell the user what is wrong", f"""iex> alias {m}
iex> message = fn
...>   :ok -> nil
{arms}
...> end
iex> message.({ty}.validate({bad}))
{s(rs.USER_MESSAGES["Characters"])}"""),
        ("3. Keep the validated value", f"""iex> alias {m}
iex> {{:ok, id}} = {ty}.parse({ex})
iex> to_string(id)
{cex}
iex> byte_size(to_string(id))
{len(c.compact_example.encode())}"""),
        ("4. Normalize before storing", f"""iex> alias {m}
iex> {ty}.compact({ex})
{cex}"""),
        ("5. Check many values at once", f"""iex> alias {m}
iex> Enum.split_with([{ex}, {bad}, ""], &{ty}.valid?/1)
{{[{ex}], [{bad}, ""]}}"""),
        ("6. Catch an invalid value", f"""iex> alias {m}
iex> {ty}.parse({bad})
{{:error, :characters}}
iex> {ty}.parse!({bad})
** ({m}.Error) {lc.MESSAGES["Characters"]}"""),
    ]


def lang(c):
    ty, m = c.ty, mod(c)
    return {
        "lang": "Elixir",
        "fence": "elixir",
        "title": c.pkg,
        "install": f"Add the package to the dependencies in `mix.exs`:\n\n```elixir\ndef deps do\n  [\n    {{:{c.lib}, \"~> {rs.VERSION}\"}}\n  ]\nend\n```",
        "requirement": f"The package needs Elixir {ELIXIR_REQUIREMENT.replace('~> ', '')} or later and has no dependencies. Its module is `{m}`.",
        "quick": f"""iex> alias {m}
iex> {ty}.validate({s(c.example)})
:ok
iex> {ty}.valid?({s(c.example)})
true
iex> {ty}.validate({s(c.bad)})
{{:error, :characters}}""",
        "tutorial": tutorial(c),
        "result": result,
        "kind": atom,
        "api_rows": [
            ["`validate(value)`", "Check a value: `:ok`, or `{:error, kind}` naming the rule it broke."],
            ["`valid?(value)`", "Check a value when only yes or no matters."],
            ["`compact(value)`", "The normalized form that is validated and stored."],
            ["`parse(value)`", f"`{{:ok, %{m}{{value: compact}}}}` or `{{:error, kind}}`."],
            ["`parse!(value)`", f"The validated `%{m}{{}}`, or raises `{m}.Error`."],
            ["`describe(kind)`", "The fixed description of an error kind; it never contains any part of the input."],
            [f"`%{m}{{}}`", "A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs."],
            [f"`{m}.Error`", "The exception raised by `parse!/1`; its `:kind` field is the rule broken."],
            ["kinds", "`:characters`, `:length`, `:checksum`, `:date`, `:structure`."],
        ] + ([["`luhn_check_passes(value)`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "null_note": "Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h " + m + "` in IEx).",
        "design": [
            "**Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.",
        ],
        "development": "mix test                          # unit tests, doctests, worked examples and the README examples\nmix compile --warnings-as-errors\nmix format --check-formatted",
        "doc_word": "`@doc` documentation",
        "package_id": c.lib,
        "source": f"lib/{c.lib}.ex",
        "names": {
            "compact_sig": "compact(value)",
            "null_clause": "; never raises for a binary",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": "validate(value)",
            "valid_means": "`:ok`",
            "rust_map": "`Ok(())` ↔ `:ok`, `Err(Error::K)` ↔ `{:error, :k}`",
        },
        "contract": [
            "`validate/1` returns either `:ok` or `{:error, kind}`, where `kind` is one of `:characters`, `:length`, `:checksum`, `:date`, `:structure`.",
            "`valid?(x)` is true exactly when `validate(x)` is `:ok`.",
            f"`parse(x)` returns `{{:error, kind}}` exactly when `validate(x)` does; otherwise `{{:ok, %{m}{{value: compact(x)}}}}`.",
            f"`parse!(x)` returns the struct, or raises `{m}.Error` with the same `kind`; its message is `describe(kind)`.",
            f"`to_string/1` of a `%{m}{{}}` gives the compact form; two structs are equal when their compact forms are equal.",
            "A non-binary argument raises `FunctionClauseError`.",
        ],
    }


def doc(text, indent="  "):
    """An ~S heredoc body, indented."""
    return "\n".join(indent + line if line.strip() else "" for line in text.split("\n"))


def source(c, edef, helpers, order):
    ty, m = c.ty, mod(c)
    i = c.info
    code = edef["code"]
    if not re.search(r"^defp compact_unchecked\(", code, flags=re.M):
        code += "\n# Removes separators; see compact/1.\ndefp compact_unchecked(value) do\n  strip_separators(value)\nend\n"
    helper_code = "\n".join(used_helper_code(code, helpers, order))
    errs = "\n".join(f"* `{atom(k)}`: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    describes = "\n\n".join(f"  def describe({atom(k)}), do: {s(t)}" for k, _, t in rs.ERRORS)
    kinds_doc = "\n".join(f"* `{atom(k)}`: {lc.kind_doc(k, c.errors)}" for k, _, _ in rs.ERRORS)
    moduledoc = f"""Validates the {i['name_en']} of {i['country_en']} ({i['name']}).

{i['description']}

{rs.md_doc(c.meta['doc'], 'luhn_check_passes')}

The rules are tried in order and the first one broken is reported:

{errs}

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

## Examples

    iex> {m}.validate({ex})
    :ok
    iex> {m}.validate({bad})
    {{:error, :characters}}
    iex> {m}.compact({ex})
    {cex}

This module is the Elixir twin of the Rust crate `{c.crate}`: same rules, same error kinds, same worked examples. The contract is in `spec/index.md`."""
    return f'''defmodule {m} do
  @moduledoc ~S"""
{doc(wrap(moduledoc))}
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
{doc(wrap(f"A {i['name_en']} ({i['country_en']}) that has passed `validate/1`, held in its compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs."))}
  """
  @type t :: %__MODULE__{{value: String.t()}}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

{doc(wrap(kinds_doc))}
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
{doc(wrap(f"Raised by `{m}.parse!/1` when a value fails validation. The `:kind` field is the rule broken; the message is `{m}.describe(kind)` and never contains any part of the input, so it is safe to log.", width=94), "    ")}
    """
    defexception [:kind]

    @type t :: %__MODULE__{{kind: {m}.kind()}}

    @impl true
    def message(%__MODULE__{{kind: kind}}), do: {m}.describe(kind)
  end

  @doc ~S"""
{doc(wrap(f"Validates a {i['name_en']} ({i['country_en']}). The value is first reduced to its compact form; the rules then run in order and the first one broken is returned as `{{:error, kind}}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the identifier was issued.", ""))}

  ## Examples

      iex> {m}.validate({ex})
      :ok
      iex> {m}.validate({bad})
      {{:error, :characters}}
  """
  @spec validate(String.t()) :: :ok | {{:error, kind()}}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> {m}.valid?({ex})
      true
      iex> {m}.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
{doc(wrap("Returns the form that is validated and stored. " + c.compact_rule + " It never fails: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once.", ""))}

  ## Examples

      iex> {m}.compact({ex})
      {cex}
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> {m}.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
{describes}

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `{m}` struct.

  ## Examples

      iex> {m}.parse({ex})
      {{:ok, %{m}{{value: {cex}}}}}
      iex> {m}.parse({bad})
      {{:error, :characters}}
  """
  @spec parse(String.t()) :: {{:ok, t()}} | {{:error, kind()}}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {{:ok, %__MODULE__{{value: compact_unchecked(value)}}}}
      {{:error, kind}} -> {{:error, kind}}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `{m}.Error` when the value
  is not valid.

  ## Examples

      iex> to_string({m}.parse!({ex}))
      {cex}
      iex> {m}.parse!({bad})
      ** ({m}.Error) {lc.MESSAGES["Characters"]}
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {{:ok, id}} -> id
      {{:error, kind}} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{{value: value}}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {{:error, kind}}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

{doc(code.rstrip())}

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

{doc(helper_code.rstrip())}
end
'''


def tests(c, edef):
    ty, m = c.ty, mod(c)
    worked = ",\n".join(f"    {{{s(v)}, {atom(r) if r != 'Ok' else ':ok'}}}" for v, r in c.examples)
    extra = edef["tests"]
    ex, bad, cex = s(c.example), s(c.bad), s(c.compact_example)
    extra_block = ""
    if extra:
        extra_block = "\n  # Scheme-specific cases, ported from the Rust crate's tests.\n\n" + doc(extra) + "\n"
    return f'''defmodule {m}Test do
  use ExUnit.Case, async: true

  import {m}
  alias {m}

  doctest {ty}

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
{worked}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {{:error, kind}})

  test "example is valid and every constructor agrees" do
    expect({ex}, :ok)
    assert valid?({ex})
    assert {{:ok, id}} = parse({ex})
    assert to_string(id) == compact({ex})
    assert to_string(id) == {cex}
    assert "#{{id}}" == {cex}
    assert parse(compact({ex})) == {{:ok, id}}
    assert parse!({ex}) == id
  end

  test "worked examples" do
    for {{value, want}} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {{:ok, %{ty}{{value: compact(value)}}}}
        kind -> assert parse(value) == {{:error, kind}}
      end
    end
  end

  test "compact is idempotent" do
    for {{value, want}} <- @worked do
      once = compact(value)
      assert compact(once) == once
      expect(once, want)
    end
  end

  test "validation is total" do
    chars = String.codepoints({ex})

    for i <- 0..(length(chars) - 1), r <- ["é", "€", "𝟘", <<0>>, "a", "Z", "-", " "] do
      value = chars |> List.replace_at(i, r) |> Enum.join()
      assert validate(value) == :ok or match?({{:error, _}}, validate(value))
      assert is_binary(compact(value))
    end

    for i <- 0..(length(chars) - 2)//1, r <- ["é", "ß", "Ñ", "𝟘"] do
      value = Enum.join(Enum.take(chars, i)) <> r <> Enum.join(Enum.drop(chars, i + 2))
      assert validate(value) == :ok or match?({{:error, _}}, validate(value))
    end

    for n <- 0..39, c <- ["0", "9", "A", "é", "€", "§"] do
      value = String.duplicate(c, n)
      assert validate(value) == :ok or match?({{:error, _}}, validate(value))
    end

    # An invalid UTF-8 binary is a binary too.
    assert match?({{:error, _}}, validate(<<0xFF, 0xFE>>))
  end

  test "a non-binary argument is a FunctionClauseError" do
    assert_raise FunctionClauseError, fn -> apply({ty}, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply({ty}, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate({bad}) == {{:error, :characters}}
    error = assert_raise {ty}.Error, fn -> parse!({bad}) end
    assert error.kind == :characters
    assert Exception.message(error) == {s(lc.MESSAGES["Characters"])}
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end
{extra_block}end
'''


def mix_exs(c):
    i = c.info
    m = mod(c)
    licenses = ", ".join(f'"{n}"' for n in rs.LICENSE.split(" OR "))
    desc = f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published."
    return f'''defmodule {m}.MixProject do
  use Mix.Project

  @version "{rs.VERSION}"
  @source_url "{lc.repo_url(c)}"
  @package_url "{lc.pkg_url(c, "elixir")}"

  def project do
    [
      app: :{c.lib},
      version: @version,
      elixir: "{ELIXIR_REQUIREMENT}",
      start_permanent: Mix.env() == :prod,
      deps: [],
      name: "{c.pkg}",
      description: {s(desc)},
      source_url: @source_url,
      homepage_url: @package_url,
      package: package(),
      docs: docs()
    ]
  end

  def application do
    [extra_applications: []]
  end

  defp package do
    [
      licenses: [{licenses}],
      maintainers: [{s(lc.AUTHOR)}],
      links: %{{"GitHub" => @package_url}},
      files: ~w(lib spec mix.exs .formatter.exs README.md LICENSE.md LICENSES)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "spec/index.md", "LICENSE.md"],
      source_url: @source_url,
      source_url_pattern: "#{{@source_url}}/blob/implementations/elixir/v#{{@version}}/implementations/elixir/%{{path}}#L%{{line}}"
    ]
  end
end
'''


FORMATTER = '''[
  inputs: ["{mix,.formatter}.exs", "{config,lib,test}/**/*.{ex,exs}"]
]
'''

GITIGNORE = """/_build/
/cover/
/deps/
/doc/
erl_crash.dump
*.ez
*.beam
/tmp/
"""


def main():
    defs = load_sections(HERE / "defs")
    helpers, order = load_helpers(HERE / "helpers.ex")
    count = 0
    files = []
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-elixir"
        out = lc.package_dir(c.crate, "elixir")
        L = lang(c)
        lc.write(out / "mix.exs", mix_exs(c))
        lc.write(out / ".formatter.exs", FORMATTER)
        lc.write(out / ".gitignore", GITIGNORE)
        lc.write_ci(out, "elixir")
        lc.write(out / "lib" / f"{c.lib}.ex", source(c, defs[name], helpers, order))
        lc.write(out / "test" / "test_helper.exs", "ExUnit.start()\n")
        lc.write(out / "test" / f"{c.lib}_test.exs", tests(c, defs[name]))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.copy_license(out)
        files += [out / "mix.exs", out / ".formatter.exs", out / "lib" / f"{c.lib}.ex",
                  out / "test" / "test_helper.exs", out / "test" / f"{c.lib}_test.exs"]
        count += 1
    if files and shutil.which("mix"):
        subprocess.run(["mix", "format", *map(str, files)], check=True, cwd=lc.ROOT)
    print(f"generated {count} Elixir packages")


if __name__ == "__main__":
    main()
