#!/usr/bin/env python3
"""Generate one self-contained Ruby gem per national identifier.

Each gem is the Ruby twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra
tests come from generator/ruby/defs/*.rb (see FORMAT.md). Gems share no code.

Usage: python3 -I generator/ruby/generate_ruby.py [slug-or-def-name ...]
Output: <crate>/<crate>-ruby/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

RUBY_MIN = "3.0"


# ---------------------------------------------------------------------------------------------
# Def and helper files use Ruby comments: "# ==== name", "# TESTS", "# ---- name: deps".

def load_sections(directory):
    out = {}
    for path in sorted(Path(directory).glob("*.rb")):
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
    return "\n".join(re.sub(r"#.*$", "", line) for line in code.split("\n"))


def used_helper_code(code, helpers, order):
    code_nc = strip_comments(code)
    used = set()
    pending = [n for n in order if re.search(rf"(?<![\w.]){n}\(", code_nc)]
    while pending:
        n = pending.pop()
        if n not in used:
            used.add(n)
            pending.extend(helpers[n][0])
    return [helpers[n][1] for n in order if n in used]


# ---------------------------------------------------------------------------------------------
# Ruby text.

def rbstr(v, ascii_only=True):
    """A double-quoted Ruby string literal; non-ASCII escaped unless ascii_only is False."""
    out = []
    for ch in v:
        o = ord(ch)
        if ch in '"\\':
            out.append("\\" + ch)
        elif ch == "#":
            out.append("\\#")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif ch == "\r":
            out.append("\\r")
        elif o < 32 or o == 127:
            out.append(f"\\x{o:02X}")
        elif o < 127 or (not ascii_only and ch.isprintable()):
            out.append(ch)
        else:
            out.append(f"\\u{{{o:x}}}")
    return '"' + "".join(out) + '"'


def wrap(text, prefix, limit=100):
    return lc.wrap(text, prefix, limit)


def comment(text, pad=""):
    """A Ruby comment paragraph wrapped at 100 columns."""
    return wrap(text, pad + "# ")


def indent(text, n):
    p = " " * n
    return "\n".join(p + line if line.strip() else "" for line in text.split("\n"))


def mod(c):
    return f"PublicProjects::{c.ty}"


def gem_name(c):
    return f"publicprojects-{c.crate}"


def require_path(c):
    return f"publicprojects/{c.lib}"


def result_lit(r):
    return "nil" if r == "Ok" else f":{r.lower()}"


def tutorial(c, lit):
    """[(title, body)]. Lines ending in "# => value" are asserted by test/test_readme.rb."""
    m = mod(c)
    ex, bad, cex = lit(c.example), lit(c.bad), lit(c.compact_example)
    msgs = "".join(f"  {k.lower()}: {lit(rs.USER_MESSAGES[k])},\n" for k in lc.KINDS).rstrip(",\n") + "\n"
    return [
        ("1. Validate what the user typed", f"""typed = {ex}
{m}.validate(typed) # => nil
{m}.valid?(typed) # => true"""),
        ("2. Tell the user what is wrong", f"""messages = {{
{msgs}}}

error = {m}.validate({bad})
error # => :characters
messages.fetch(error) # => {lit(rs.USER_MESSAGES["Characters"])}"""),
        ("3. Keep the validated value", f"""number = {m}::Identifier.parse({ex})
number.value # => {cex}
number.to_s # => {cex}
"stored #{{number.value.length}} characters" # => "stored {len(c.compact_example)} characters\""""),
        ("4. Normalize before storing", f"""{m}.compact({ex}) # => {cex}"""),
        ("5. Check many values at once", f"""inputs = [{ex}, {bad}, ""]
inputs.select {{ |value| {m}.valid?(value) }} # => [{ex}]
inputs.count {{ |value| {m}.validate(value) }} # => 2"""),
        ("6. Catch an invalid value", f"""error =
  begin
    {m}::Identifier.parse({bad})
  rescue {m}::Error => e
    e
  end
error.kind # => :characters
error.message # => {lit(rs.ERRORS[0][2])}
{m}.describe(:characters) # => {lit(rs.ERRORS[0][2])}

{m}::Identifier.try_parse({bad}) # => nil"""),
    ]


def quick(c, lit):
    m = mod(c)
    return f"""# A well-formed value passes.
{m}.validate({lit(c.example)}) # => nil
{m}.valid?({lit(c.example)}) # => true

# A malformed value fails with the rule it broke.
{m}.validate({lit(c.bad)}) # => :characters"""


def readme_lit(v):
    return rbstr(v, ascii_only=False)


def lang(c):
    m = mod(c)
    gem = gem_name(c)
    req = f'require "{require_path(c)}"'
    return {
        "lang": "Ruby",
        "fence": "ruby",
        "title": c.pkg,
        "install": f"```sh\ngem install {gem}\n```\n\nOr in a Gemfile:\n\n```ruby\ngem \"{gem}\"\n```",
        "requirement": f"The gem needs Ruby {RUBY_MIN} or later and has no dependencies. Load it with `{req}`; everything lives in the module `{m}`, so gems of this family can be loaded together.",
        "quick": f"{req}\n\n{quick(c, readme_lit)}",
        "tutorial": [(t, f"{req}\n\n{body}") for t, body in tutorial(c, readme_lit)],
        "result": lambda r: result_lit(r),
        "kind": lambda k: f":{k.lower()}",
        "api_rows": [
            [f"`{m}.validate(value) -> Symbol or nil`", "Check a value; on failure, name the rule it broke."],
            [f"`{m}.valid?(value) -> true or false`", "Check a value when only yes or no matters."],
            [f"`{m}.compact(value) -> String`", "The normalized form that is validated and stored."],
            [f"`{m}.describe(kind) -> String`", "A fixed description of an error kind."],
            [f"`{m}::Identifier`", "A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form."],
            [f"`{m}::Error`", "Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`."],
            [f"`{m}::KINDS`", "The five error kinds, in order."],
        ] + [[f"`{m}.{n}(value) -> true or false`", "An extra check published by the scheme; see its documentation."] for n in c.extras],
        "null_note": "A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).",
        "design": [
            "**Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.",
        ],
        "development": "rake test               # unit tests, worked examples and the README examples\nruby -wc lib/**/*.rb     # syntax and warnings\ngem build *.gemspec",
        "doc_word": "YARD documentation comments",
        "package_id": gem,
        "source": f"lib/{require_path(c)}.rb",
        "names": {
            "compact_sig": f"{m}.compact(value) -> String",
            "null_clause": "; raises `TypeError` only for a value that is not a `String`",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": f"{m}.validate(value) -> Symbol or nil",
            "valid_means": "`nil`",
            "rust_map": "`Ok(())` ↔ `nil`, `Err(Error::Checksum)` ↔ `:checksum`, and likewise for each kind",
        },
        "contract": [
            "`valid?(x)` is true exactly when `validate(x)` is `nil`.",
            "`Identifier.parse(x)` (and `Identifier.new(x)`) raises `Error` with `#kind == k` exactly when `validate(x)` is `k`; otherwise it holds `compact(x)`.",
            "`Identifier.try_parse(x)` is `nil` exactly when `parse` would raise.",
            "`#value` and `#to_s` give the compact form; `==`, `eql?`, `hash` and `<=>` use it. Instances are frozen.",
            "A value that is not a `String` raises `TypeError` from every function. A `String` in any encoding, valid or not, never raises.",
        ],
    }


def yard(text, pad):
    return comment(text, pad)


def source(c, rdef, helpers, order):
    ty = c.ty
    i = c.info
    code = rdef["code"]
    if not re.search(r"^def compact_unchecked\(", code, flags=re.M):
        code += "\n# Separators removed; see compact.\n#\n# @param value [String]\n# @return [String]\ndef compact_unchecked(value)\n  strip_separators(value)\nend\n"
    helper_code = "\n".join(used_helper_code(code, helpers, order))
    errs = "\n".join(wrap(f"- +:{k.lower()}+: {rs.ERROR_GUIDE[k]}.", "  #   ")[0:].replace("  #   - ", "  # - ", 1) for k in c.errors)
    kinds_doc = "\n".join(wrap(f"- +:{k.lower()}+: {lc.kind_doc(k, c.errors)}", "    #   ").replace("    #   - ", "    # - ", 1) for k, _, _ in rs.ERRORS)
    descriptions = ",\n".join(f"      {k.lower()}: {rbstr(t)}" for k, _, t in rs.ERRORS)
    ex, cex = rbstr(c.example, False), rbstr(c.compact_example, False)
    m = mod(c)
    publics = "".join(f"\n    public :{n}\n" for n in c.extras)
    return f'''# frozen_string_literal: true

require_relative "{c.lib}/version"

# The Public Projects family of national-identifier validators. Each gem of the family defines
# one module inside this namespace, so any number of them can be loaded together.
module PublicProjects
{comment(f"Validate the {i['name_en']} of {i['country_en']} ({i['name']}).", "  ")}
  #
{comment(i['description'], "  ")}
  #
{comment(rs.md_doc(c.meta['doc']), "  ")}
  #
  # The rules are tried in order and the first one broken is reported:
  #
{errs}
  #
  # Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  # that passes is well formed; it does not prove that the identifier was issued.
  #
  # Input is read as UTF-8. A String in another encoding is converted first, and bytes that are
  # not valid in their encoding never raise: they are read as U+FFFD, which no scheme accepts.
  #
  # @example
  #   require "{require_path(c)}"
  #
  #   {m}.validate({ex}) # => nil
  #   number = {m}::Identifier.parse({ex})
  #   number.value # => {cex}
  #
{comment(f"This gem is the Ruby twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md.", "  ")}
  module {ty}
    # The error kinds, in the order of the Rust crate's +Error+ variants. They are the same in
    # every gem of this family; a kind carries no part of the rejected input, so it is safe to
    # log.
    #
{kinds_doc}
    KINDS = %i[characters length checksum date structure].freeze

    # A short lower-case description of each error kind, the same text as the Rust crate's
    # +Display+. It never contains any part of the input.
    DESCRIPTIONS = {{
{descriptions}
    }}.freeze
    private_constant :DESCRIPTIONS

{comment(f"Raised by Identifier.parse for a value that {ty}.validate rejects.", "    ")}
    #
{comment("Its {#kind} names the rule broken and its message is that kind's description (see {" + ty + ".describe}); neither contains any part of the input, so it is safe to log.", "    ")}
    class Error < ArgumentError
      # @return [Symbol] the rule the value broke, one of {{KINDS}}.
      attr_reader :kind

      # @param kind [Symbol] one of {{KINDS}}.
      # @raise [ArgumentError] if +kind+ is not one of {{KINDS}}.
      def initialize(kind)
        @kind = kind
        super({ty}.describe(kind))
      end
    end

{comment(f"A {i['name_en']} ({i['country_en']}) that has passed {ty}.validate, held in its compact form.", "    ")}
    #
{comment(rs.md_doc(c.meta['doc']), "    ")}
    #
    # Constructing one validates first (+new+ and {{.parse}} raise {{Error}}; {{.try_parse}} returns
    # nil), so holding one proves the value is well formed. Instances are frozen. Equality,
    # hashing and ordering use the compact form, so two spellings of the same identifier are
    # equal.
    class Identifier
      include Comparable

      # @return [String] the identifier in its compact form.
      attr_reader :value

      # Validate the identifier and keep its compact form.
      #
      # @param value [String]
      # @return [Identifier]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def self.parse(value)
        new(value)
      end

      # Like {{.parse}}, but return nil instead of raising for an invalid value.
      #
      # @param value [String]
      # @return [Identifier, nil]
      # @raise [TypeError] if +value+ is not a String.
      def self.try_parse(value)
        {ty}.valid?(value) ? new(value) : nil
      end

      # Validate +value+ and keep its compact form.
      #
      # @param value [String]
      # @raise [Error] naming the first rule broken.
      # @raise [TypeError] if +value+ is not a String.
      def initialize(value)
        kind = {ty}.validate(value)
        raise Error, kind if kind

        @value = {ty}.compact(value).freeze
        freeze
      end

      # @return [String] the compact form, without separators.
      def to_s
        @value
      end

      # @return [String]
      def inspect
        "#<#{{self.class.name}} #{{@value.inspect}}>"
      end

      # Orders by the compact form.
      #
      # @param other [Object]
      # @return [Integer, nil] nil when +other+ is not an Identifier.
      def <=>(other)
        other.is_a?(Identifier) ? @value <=> other.value : nil
      end

      # True when both hold the same compact form.
      #
      # @param other [Object]
      # @return [Boolean]
      def ==(other)
        other.is_a?(Identifier) && @value == other.value
      end
      alias eql? ==

      # @return [Integer] a hash of the compact form.
      def hash
        [Identifier, @value].hash
      end
    end

    class << self
{comment(f"Validate a {i['name_en']} ({i['country_en']}). The value is first reduced to its compact form; the rules then run in order and the first one broken is returned.", "      ")}
      #
      # A passing value is well formed; it is not proof that the identifier was issued.
      #
      # @param value [String]
      # @return [Symbol, nil] nil when every rule passes, otherwise the first rule broken, one of
      #   {{KINDS}}.
      # @raise [TypeError] if +value+ is not a String.
      def validate(value)
        # Separators are removed first, then the identifier's own rules run on what remains.
        validate_compact(compact_unchecked(utf8(value)))
      end

      # True when {{.validate}} accepts the identifier.
      #
      # @param value [String]
      # @return [Boolean]
      # @raise [TypeError] if +value+ is not a String.
      def valid?(value)
        validate(value).nil?
      end

{comment(c.compact_rule, "      ")}
      #
{comment(".validate calls this first, and Identifier stores its result. It never fails on a String: validation, not normalization, decides whether a value is acceptable. Applying it twice gives the same result as applying it once. The result is a UTF-8 String.", "      ")}
      #
      # @param value [String]
      # @return [String]
      # @raise [TypeError] if +value+ is not a String.
      def compact(value)
        compact_unchecked(utf8(value)).dup
      end

      # A short lower-case description of an error kind, the same text as the Rust crate's
      # +Display+. It never contains any part of the input.
      #
      # @param kind [Symbol] one of {{KINDS}}.
      # @return [String]
      # @raise [ArgumentError] if +kind+ is not one of {{KINDS}}.
      def describe(kind)
        DESCRIPTIONS.fetch(kind) {{ raise ArgumentError, "unknown error kind" }}
      end

      private

      # The value as a valid UTF-8 String. A String in another encoding is converted; bytes that
      # are not valid in their encoding become U+FFFD. Raises TypeError, without echoing the
      # value, for anything that is not a String.
      #
      # @param value [String]
      # @return [String]
      def utf8(value)
        raise TypeError, "expected String, got #{{value.class}}" unless value.is_a?(String)

        s =
          if value.encoding == Encoding::UTF_8
            value
          elsif value.encoding == Encoding::BINARY || value.encoding == Encoding::US_ASCII
            value.dup.force_encoding(Encoding::UTF_8)
          else
            begin
              value.encode(Encoding::UTF_8, invalid: :replace, undef: :replace)
            rescue EncodingError
              value.dup.force_encoding(Encoding::UTF_8)
            end
          end
        s.valid_encoding? ? s : s.scrub
      end

      # -----------------------------------------------------------------------------------------
      # The validator. It receives the compact form and applies the scheme's rules in order,
      # returning the first rule broken, or nil when every rule passes. It returns exactly what
      # the Rust crate's validator returns for the same input.

{indent(code.strip(), 6)}
{publics}
      # -----------------------------------------------------------------------------------------
      # Private helpers. Each identifier gem carries its own copy of the helpers it uses, so the
      # gems share no code and have no dependencies.

{indent(helper_code.strip(), 6)}
    end
  end
end
'''.replace("\n\n\n", "\n\n")


def version_file(c):
    return f'''# frozen_string_literal: true

module PublicProjects
  module {c.ty}
    # The gem version.
    VERSION = {rbstr(rs.VERSION)}
  end
end
'''


def tests(c, rdef):
    ty = c.ty
    m = mod(c)
    extra = rdef["tests"]
    worked = ",\n".join(f"    [{rbstr(v)}, {result_lit(r)}]" for v, r in c.examples)
    ex, bad, cex = rbstr(c.example), rbstr(c.bad), rbstr(c.compact_example)
    # A cut-off UTF-8 sequence to append to the binary example; it must be binary too when the
    # example is not ASCII, or Ruby refuses to concatenate the two.
    cut = '"\\xE2\\x82"' if c.example.isascii() else '"\\xE2\\x82".b'
    extra_block = ""
    if extra:
        extra_block = "\n  # Scheme-specific cases, ported from the Rust crate's tests.\n\n" + indent(extra, 2) + "\n"
    return f'''# frozen_string_literal: true

# Tests for {m}: the contract in spec/index.md, the worked examples, and the scheme's own
# cases.

require "minitest/autorun"
require "{require_path(c)}"

class Test{ty} < Minitest::Test
  ID = {m}

  # Every worked example in spec/index.md, with its documented result (nil when valid).
  WORKED = [
{worked}
  ].freeze

  # Assert the result of validate for one value; nil means valid.
  def assert_kind(value, expected)
    if expected.nil?
      assert_nil ID.validate(value), value
    else
      assert_equal expected, ID.validate(value), value
    end
  end

  def test_example_is_valid_and_every_constructor_agrees
    assert_kind {ex}, nil
    assert ID.valid?({ex})
    number = ID::Identifier.parse({ex})
    assert_equal {cex}, number.value
    assert_equal ID.compact({ex}), number.value
    assert_equal number.value, number.to_s
    assert_equal number, ID::Identifier.new({ex})
    assert_equal number, ID::Identifier.try_parse({ex})
    assert_equal number.hash, ID::Identifier.parse(ID.compact({ex})).hash
    assert number.eql?(ID::Identifier.parse({ex}))
    assert_equal 0, number <=> ID::Identifier.parse({ex})
    assert_nil number <=> number.value
    refute_equal number, number.value
    assert_equal 1, [number, ID::Identifier.parse({ex})].uniq.length
    assert_equal({{ number => 1 }}, {{ ID::Identifier.parse({ex}) => 1 }})
    assert_includes number.inspect, number.value
    assert_equal Encoding::UTF_8, number.value.encoding
  end

  def test_values_are_frozen
    number = ID::Identifier.parse({ex})
    assert_predicate number, :frozen?
    assert_predicate number.value, :frozen?
    refute_respond_to number, :value=
    assert_raises(FrozenError) {{ number.instance_variable_set(:@value, "0") }}
    assert_equal number, Marshal.load(Marshal.dump(number))
    error = Marshal.load(Marshal.dump(ID::Error.new(:checksum)))
    assert_equal :checksum, error.kind
    raw = String.new({ex}, encoding: Encoding::UTF_8)
    assert_equal number, ID::Identifier.parse(raw)
    assert_equal number, ID::Identifier.new(raw)
    assert_equal number, ID::Identifier.try_parse(raw)
    refute_predicate raw, :frozen?
    compacted = ID.compact(raw)
    refute_same raw, compacted
    refute_predicate compacted, :frozen?
  end

  def test_worked_examples
    WORKED.each do |value, expected|
      assert_kind value, expected
      assert_equal expected.nil?, ID.valid?(value), value
      if expected.nil?
        assert_equal ID.compact(value), ID::Identifier.parse(value).value
      else
        error = assert_raises(ID::Error) {{ ID::Identifier.parse(value) }}
        assert_equal expected, error.kind
        assert_nil ID::Identifier.try_parse(value)
      end
    end
  end

  def test_compact_is_idempotent
    WORKED.each do |value, expected|
      once = ID.compact(value)
      assert_equal once, ID.compact(once), value
      assert_kind once, expected
    end
  end

  def test_validation_is_total
    allowed = [nil, *ID::KINDS]
    chars = {ex}.chars
    chars.each_index do |i|
      ["\\u00e9", "\\u20ac", "\\u{{1d7d8}}", "\\u0000", "a", "Z", "-", " "].each do |replacement|
        value = (chars[0...i] + [replacement] + chars[(i + 1)..]).join
        assert_includes allowed, ID.validate(value)
        assert_kind_of String, ID.compact(value)
      end
    end
    (chars.length - 1).times do |i|
      ["\\u00e9", "\\u00df", "\\u00d1", "\\u{{1d7d8}}"].each do |replacement|
        value = (chars[0...i] + [replacement] + chars[(i + 2)..]).join
        assert_includes allowed, ID.validate(value)
      end
    end
    40.times do |n|
      ["0", "9", "A", "\\u00e9", "\\u20ac", "\\u00a7"].each do |c|
        assert_includes allowed, ID.validate(c * n)
      end
    end
  end

  def test_any_encoding_is_read_as_utf8_and_never_raises
    allowed = [nil, *ID::KINDS]
    samples = [
      "\\xFF\\xFE".b,
      String.new("\\xC3", encoding: Encoding::UTF_8),
      String.new({ex}.b + {cut}, encoding: Encoding::UTF_8),
      {ex}.encode(Encoding::UTF_16LE),
      {ex}.encode(Encoding::ISO_8859_1, undef: :replace),
      String.new({ex}, encoding: Encoding::UTF_7),
      {ex}.b,
      String.new("\\x80", encoding: Encoding::US_ASCII)
    ]
    samples.each do |value|
      assert_includes allowed, ID.validate(value)
      assert_equal Encoding::UTF_8, ID.compact(value).encoding
      assert_predicate ID.compact(value), :valid_encoding?
    end
    assert_kind {ex}.encode(Encoding::UTF_16LE), nil
    assert_kind {ex}.b, nil
  end

  def test_non_strings_are_programming_errors
    [nil, 9_434_765_919, :symbol, ["list"], Object.new].each do |wrong|
      assert_raises(TypeError) {{ ID.validate(wrong) }}
      assert_raises(TypeError) {{ ID.valid?(wrong) }}
      assert_raises(TypeError) {{ ID.compact(wrong) }}
      assert_raises(TypeError) {{ ID::Identifier.parse(wrong) }}
      assert_raises(TypeError) {{ ID::Identifier.try_parse(wrong) }}
    end
  end

  def test_errors_name_the_rule_and_never_echo_the_input
    assert_kind {bad}, :characters
    error = assert_raises(ID::Error) {{ ID::Identifier.parse({bad}) }}
    assert_equal :characters, error.kind
    assert_equal ID.describe(:characters), error.message
    refute_includes error.message, "\\u00a7"
    refute_includes error.inspect, "\\u00a7"
    assert_kind_of ArgumentError, error
    assert_equal "the check digit or check letter does not match", ID.describe(:checksum)
    assert_equal %i[characters length checksum date structure], ID::KINDS
    assert_predicate ID::KINDS, :frozen?
    assert_raises(ArgumentError) {{ ID.describe(:other) }}
    assert_raises(ArgumentError) {{ ID::Error.new(:other) }}
  end
{extra_block}end
'''


def assertions(body):
    """Turn README lines "expr # => value" into minitest assertions."""
    out = []
    for line in body.split("\n"):
        mt = re.match(r"^(\s*)(.+?) # => (.+)$", line)
        if not mt:
            out.append(line)
        elif mt.group(3) == "nil":
            out.append(f"{mt.group(1)}assert_nil({mt.group(2)})")
        else:
            out.append(f"{mt.group(1)}assert_equal({mt.group(3)}, {mt.group(2)})")
    return "\n".join(out)


def readme_tests(c):
    blocks = [f"  # README: Quick start.\n  def test_quick_start\n{indent(assertions(quick(c, rbstr)), 4)}\n  end"]
    for n, (title, body) in enumerate(tutorial(c, rbstr), 1):
        blocks.append(f"  # README: {title}.\n  def test_tutorial_{n}\n{indent(assertions(body), 4)}\n  end")
    return f'''# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "{require_path(c)}"

class Test{c.ty}Readme < Minitest::Test
{(chr(10) * 2).join(blocks)}
end
'''


def gemspec(c):
    i = c.info
    repo = lc.REPOSITORY.format(name=c.pkg)
    summary = f"Validate the {i['name_en']} of {i['country_en']}: format, embedded date and check digit where published."
    desc = f"The Ruby twin of the Rust crate {c.crate}: validate the {i['name_en']} of {i['country_en']} ({i['name']}) with the same rules, error kinds and worked examples. No dependencies."
    licenses = ", ".join(rbstr(x) for x in rs.LICENSE.split(" OR "))
    return f'''# frozen_string_literal: true

require_relative "lib/{require_path(c)}/version"

Gem::Specification.new do |spec|
  spec.name = "{gem_name(c)}"
  spec.version = PublicProjects::{c.ty}::VERSION
  spec.authors = ["{lc.AUTHOR}"]
  spec.email = ["{lc.AUTHOR_EMAIL}"]
  spec.summary = {rbstr(summary, False)}
  spec.description = {rbstr(desc, False)}
  spec.homepage = "{repo}"
  spec.licenses = [{licenses}]
  spec.required_ruby_version = ">= {RUBY_MIN}"
  spec.metadata = {{
    "source_code_uri" => "{repo}",
    "documentation_uri" => "{repo}/blob/main/spec/index.md",
    "rubygems_mfa_required" => "true"
  }}
  spec.files = Dir.glob(["lib/**/*.rb", "README.md", "LICENSE.md", "LICENSES/**/*", "spec/index.md"], base: __dir__)
  spec.require_paths = ["lib"]
end
'''


RAKEFILE = '''# frozen_string_literal: true

require "rake/testtask"

Rake::TestTask.new(:test) do |t|
  t.libs << "lib" << "test"
  t.test_files = FileList["test/test_*.rb"]
  t.warning = true
end

task default: :test
'''

GITIGNORE = """*.gem
/pkg/
/.yardoc/
/doc/
/coverage/
Gemfile.lock
"""


def main():
    defs = load_sections(HERE / "defs")
    helpers, order = load_helpers(HERE / "helpers.rb")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-ruby"
        c.extras = re.findall(r"^pub fn (\w+)\(", c.meta["code"], flags=re.M)
        out = lc.package_dir(c.crate, "ruby")
        L = lang(c)
        lc.write(out / f"{gem_name(c)}.gemspec", gemspec(c))
        lc.write(out / "lib" / f"{require_path(c)}.rb", source(c, defs[name], helpers, order))
        lc.write(out / "lib" / "publicprojects" / c.lib / "version.rb", version_file(c))
        lc.write(out / "test" / f"test_{c.lib}.rb", tests(c, defs[name]))
        lc.write(out / "test" / "test_readme.rb", readme_tests(c))
        lc.write(out / "Rakefile", RAKEFILE)
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", GITIGNORE)
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("ruby"))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} Ruby packages")


if __name__ == "__main__":
    main()
