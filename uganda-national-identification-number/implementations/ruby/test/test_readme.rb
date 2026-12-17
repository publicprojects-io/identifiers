# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/uganda_national_identification_number"

class TestUgandaNationalIdentificationNumberReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::UgandaNationalIdentificationNumber.validate("CM90123456ABCD"))
    assert_equal(true, PublicProjects::UgandaNationalIdentificationNumber.valid?("CM90123456ABCD"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::UgandaNationalIdentificationNumber.validate("\u{a7}M90123456ABCD"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "CM90123456ABCD"
    assert_nil(PublicProjects::UgandaNationalIdentificationNumber.validate(typed))
    assert_equal(true, PublicProjects::UgandaNationalIdentificationNumber.valid?(typed))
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

    error = PublicProjects::UgandaNationalIdentificationNumber.validate("\u{a7}M90123456ABCD")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::UgandaNationalIdentificationNumber::Identifier.parse("CM90123456ABCD")
    assert_equal("CM90123456ABCD", number.value)
    assert_equal("CM90123456ABCD", number.to_s)
    assert_equal("stored 14 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("CM90123456ABCD", PublicProjects::UgandaNationalIdentificationNumber.compact("CM90123456ABCD"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["CM90123456ABCD", "\u{a7}M90123456ABCD", ""]
    assert_equal(["CM90123456ABCD"], inputs.select { |value| PublicProjects::UgandaNationalIdentificationNumber.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::UgandaNationalIdentificationNumber.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::UgandaNationalIdentificationNumber::Identifier.parse("\u{a7}M90123456ABCD")
      rescue PublicProjects::UgandaNationalIdentificationNumber::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::UgandaNationalIdentificationNumber.describe(:characters))

    assert_nil(PublicProjects::UgandaNationalIdentificationNumber::Identifier.try_parse("\u{a7}M90123456ABCD"))
  end
end
