# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/romania_cod_numeric_personal"

class TestRomaniaCodNumericPersonalReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::RomaniaCodNumericPersonal.validate("1800101221144"))
    assert_equal(true, PublicProjects::RomaniaCodNumericPersonal.valid?("1800101221144"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::RomaniaCodNumericPersonal.validate("\u{a7}800101221144"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "1800101221144"
    assert_nil(PublicProjects::RomaniaCodNumericPersonal.validate(typed))
    assert_equal(true, PublicProjects::RomaniaCodNumericPersonal.valid?(typed))
  end

  # README: 2. Tell the user what is wrong.
  def test_tutorial_2
    messages = {
      characters: "This number contains characters that are not allowed.",
      length: "This number has the wrong number of characters.",
      checksum: "This number looks mistyped: its check digit does not match.",
      date: "The date of birth in this number is not a real date.",
      structure: "This number does not follow the issuing rules."
    }

    error = PublicProjects::RomaniaCodNumericPersonal.validate("\u{a7}800101221144")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::RomaniaCodNumericPersonal::Identifier.parse("1800101221144")
    assert_equal("1800101221144", number.value)
    assert_equal("1800101221144", number.to_s)
    assert_equal("stored 13 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("1800101221144", PublicProjects::RomaniaCodNumericPersonal.compact("1800101221144"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["1800101221144", "\u{a7}800101221144", ""]
    assert_equal(["1800101221144"], inputs.select { |value| PublicProjects::RomaniaCodNumericPersonal.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::RomaniaCodNumericPersonal.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::RomaniaCodNumericPersonal::Identifier.parse("\u{a7}800101221144")
      rescue PublicProjects::RomaniaCodNumericPersonal::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::RomaniaCodNumericPersonal.describe(:characters))

    assert_nil(PublicProjects::RomaniaCodNumericPersonal::Identifier.try_parse("\u{a7}800101221144"))
  end
end
