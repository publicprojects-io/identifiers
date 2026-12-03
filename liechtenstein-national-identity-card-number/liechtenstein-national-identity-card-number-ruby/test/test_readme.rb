# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/liechtenstein_national_identity_card_number"

class TestLiechtensteinNationalIdentityCardNumberReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::LiechtensteinNationalIdentityCardNumber.validate("ID022143586"))
    assert_equal(true, PublicProjects::LiechtensteinNationalIdentityCardNumber.valid?("ID022143586"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::LiechtensteinNationalIdentityCardNumber.validate("\u{a7}D022143586"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "ID022143586"
    assert_nil(PublicProjects::LiechtensteinNationalIdentityCardNumber.validate(typed))
    assert_equal(true, PublicProjects::LiechtensteinNationalIdentityCardNumber.valid?(typed))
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

    error = PublicProjects::LiechtensteinNationalIdentityCardNumber.validate("\u{a7}D022143586")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::LiechtensteinNationalIdentityCardNumber::Identifier.parse("ID022143586")
    assert_equal("ID022143586", number.value)
    assert_equal("ID022143586", number.to_s)
    assert_equal("stored 11 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("ID022143586", PublicProjects::LiechtensteinNationalIdentityCardNumber.compact("ID022143586"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["ID022143586", "\u{a7}D022143586", ""]
    assert_equal(["ID022143586"], inputs.select { |value| PublicProjects::LiechtensteinNationalIdentityCardNumber.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::LiechtensteinNationalIdentityCardNumber.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::LiechtensteinNationalIdentityCardNumber::Identifier.parse("\u{a7}D022143586")
      rescue PublicProjects::LiechtensteinNationalIdentityCardNumber::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::LiechtensteinNationalIdentityCardNumber.describe(:characters))

    assert_nil(PublicProjects::LiechtensteinNationalIdentityCardNumber::Identifier.try_parse("\u{a7}D022143586"))
  end
end
