# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/united_kingdom_national_insurance_number"

class TestUnitedKingdomNationalInsuranceNumberReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("AB 12 34 56 C"))
    assert_equal(true, PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?("AB 12 34 56 C"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("\u{a7}B 12 34 56 C"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "AB 12 34 56 C"
    assert_nil(PublicProjects::UnitedKingdomNationalInsuranceNumber.validate(typed))
    assert_equal(true, PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?(typed))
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

    error = PublicProjects::UnitedKingdomNationalInsuranceNumber.validate("\u{a7}B 12 34 56 C")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.parse("AB 12 34 56 C")
    assert_equal("AB123456C", number.value)
    assert_equal("AB123456C", number.to_s)
    assert_equal("stored 9 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("AB123456C", PublicProjects::UnitedKingdomNationalInsuranceNumber.compact("AB 12 34 56 C"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["AB 12 34 56 C", "\u{a7}B 12 34 56 C", ""]
    assert_equal(["AB 12 34 56 C"], inputs.select { |value| PublicProjects::UnitedKingdomNationalInsuranceNumber.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::UnitedKingdomNationalInsuranceNumber.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.parse("\u{a7}B 12 34 56 C")
      rescue PublicProjects::UnitedKingdomNationalInsuranceNumber::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::UnitedKingdomNationalInsuranceNumber.describe(:characters))

    assert_nil(PublicProjects::UnitedKingdomNationalInsuranceNumber::Identifier.try_parse("\u{a7}B 12 34 56 C"))
  end
end
