# frozen_string_literal: true

# Tests for PublicProjects::LuxembourgMatricule: the contract in spec/index.md, the worked examples, and the scheme's own
# cases.

require "minitest/autorun"
require "publicprojects/luxembourg_matricule"

class TestLuxembourgMatricule < Minitest::Test
  ID = PublicProjects::LuxembourgMatricule

  # Every worked example in spec/index.md, with its documented result (nil when valid).
  WORKED = [
    ["1893 1201 05732", nil],
    ["1893120105742", :checksum],
    ["1893120105733", :checksum],
    ["1893130105732", :date],
    ["189312010573", :length],
    ["\u{a7}893 1201 05732", :characters]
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
    assert_kind "1893 1201 05732", nil
    assert ID.valid?("1893 1201 05732")
    number = ID::Identifier.parse("1893 1201 05732")
    assert_equal "1893120105732", number.value
    assert_equal ID.compact("1893 1201 05732"), number.value
    assert_equal number.value, number.to_s
    assert_equal number, ID::Identifier.new("1893 1201 05732")
    assert_equal number, ID::Identifier.try_parse("1893 1201 05732")
    assert_equal number.hash, ID::Identifier.parse(ID.compact("1893 1201 05732")).hash
    assert number.eql?(ID::Identifier.parse("1893 1201 05732"))
    assert_equal 0, number <=> ID::Identifier.parse("1893 1201 05732")
    assert_nil number <=> number.value
    refute_equal number, number.value
    assert_equal 1, [number, ID::Identifier.parse("1893 1201 05732")].uniq.length
    assert_equal({ number => 1 }, { ID::Identifier.parse("1893 1201 05732") => 1 })
    assert_includes number.inspect, number.value
    assert_equal Encoding::UTF_8, number.value.encoding
  end

  def test_values_are_frozen
    number = ID::Identifier.parse("1893 1201 05732")
    assert_predicate number, :frozen?
    assert_predicate number.value, :frozen?
    refute_respond_to number, :value=
    assert_raises(FrozenError) { number.instance_variable_set(:@value, "0") }
    assert_equal number, Marshal.load(Marshal.dump(number))
    error = Marshal.load(Marshal.dump(ID::Error.new(:checksum)))
    assert_equal :checksum, error.kind
    raw = String.new("1893 1201 05732", encoding: Encoding::UTF_8)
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
        error = assert_raises(ID::Error) { ID::Identifier.parse(value) }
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
    chars = "1893 1201 05732".chars
    chars.each_index do |i|
      ["\u00e9", "\u20ac", "\u{1d7d8}", "\u0000", "a", "Z", "-", " "].each do |replacement|
        value = (chars[0...i] + [replacement] + chars[(i + 1)..]).join
        assert_includes allowed, ID.validate(value)
        assert_kind_of String, ID.compact(value)
      end
    end
    (chars.length - 1).times do |i|
      ["\u00e9", "\u00df", "\u00d1", "\u{1d7d8}"].each do |replacement|
        value = (chars[0...i] + [replacement] + chars[(i + 2)..]).join
        assert_includes allowed, ID.validate(value)
      end
    end
    40.times do |n|
      ["0", "9", "A", "\u00e9", "\u20ac", "\u00a7"].each do |c|
        assert_includes allowed, ID.validate(c * n)
      end
    end
  end

  def test_any_encoding_is_read_as_utf8_and_never_raises
    allowed = [nil, *ID::KINDS]
    samples = [
      "\xFF\xFE".b,
      String.new("\xC3", encoding: Encoding::UTF_8),
      String.new("1893 1201 05732".b + "\xE2\x82", encoding: Encoding::UTF_8),
      "1893 1201 05732".encode(Encoding::UTF_16LE),
      "1893 1201 05732".encode(Encoding::ISO_8859_1, undef: :replace),
      String.new("1893 1201 05732", encoding: Encoding::UTF_7),
      "1893 1201 05732".b,
      String.new("\x80", encoding: Encoding::US_ASCII)
    ]
    samples.each do |value|
      assert_includes allowed, ID.validate(value)
      assert_equal Encoding::UTF_8, ID.compact(value).encoding
      assert_predicate ID.compact(value), :valid_encoding?
    end
    assert_kind "1893 1201 05732".encode(Encoding::UTF_16LE), nil
    assert_kind "1893 1201 05732".b, nil
  end

  def test_non_strings_are_programming_errors
    [nil, 9_434_765_919, :symbol, ["list"], Object.new].each do |wrong|
      assert_raises(TypeError) { ID.validate(wrong) }
      assert_raises(TypeError) { ID.valid?(wrong) }
      assert_raises(TypeError) { ID.compact(wrong) }
      assert_raises(TypeError) { ID::Identifier.parse(wrong) }
      assert_raises(TypeError) { ID::Identifier.try_parse(wrong) }
    end
  end

  def test_errors_name_the_rule_and_never_echo_the_input
    assert_kind "\u{a7}893 1201 05732", :characters
    error = assert_raises(ID::Error) { ID::Identifier.parse("\u{a7}893 1201 05732") }
    assert_equal :characters, error.kind
    assert_equal ID.describe(:characters), error.message
    refute_includes error.message, "\u00a7"
    refute_includes error.inspect, "\u00a7"
    assert_kind_of ArgumentError, error
    assert_equal "the check digit or check letter does not match", ID.describe(:checksum)
    assert_equal %i[characters length checksum date structure], ID::KINDS
    assert_predicate ID::KINDS, :frozen?
    assert_raises(ArgumentError) { ID.describe(:other) }
    assert_raises(ArgumentError) { ID::Error.new(:other) }
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  def test_rejects_each_check_digit
    # The example with its Luhn digit (position 12) changed from 3 to 4.
    assert_kind "1893120105742", :checksum
    # The example with its Verhoeff digit (position 13) changed from 2 to 3.
    assert_kind "1893120105733", :checksum
    # Month 13 does not exist, so the date rule fires before either check digit.
    assert_kind "1893130105732", :date
  end

  def test_covers_worked_cases
    assert_kind "189312010573", :length
  end
end
