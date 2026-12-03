# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/singapore_national_registration_identity_card"

class TestSingaporeNationalRegistrationIdentityCardReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("S1234567D"))
    assert_equal(true, PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?("S1234567D"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("\u{a7}1234567D"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "S1234567D"
    assert_nil(PublicProjects::SingaporeNationalRegistrationIdentityCard.validate(typed))
    assert_equal(true, PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?(typed))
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

    error = PublicProjects::SingaporeNationalRegistrationIdentityCard.validate("\u{a7}1234567D")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.parse("S1234567D")
    assert_equal("S1234567D", number.value)
    assert_equal("S1234567D", number.to_s)
    assert_equal("stored 9 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("S1234567D", PublicProjects::SingaporeNationalRegistrationIdentityCard.compact("S1234567D"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["S1234567D", "\u{a7}1234567D", ""]
    assert_equal(["S1234567D"], inputs.select { |value| PublicProjects::SingaporeNationalRegistrationIdentityCard.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::SingaporeNationalRegistrationIdentityCard.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.parse("\u{a7}1234567D")
      rescue PublicProjects::SingaporeNationalRegistrationIdentityCard::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::SingaporeNationalRegistrationIdentityCard.describe(:characters))

    assert_nil(PublicProjects::SingaporeNationalRegistrationIdentityCard::Identifier.try_parse("\u{a7}1234567D"))
  end
end
