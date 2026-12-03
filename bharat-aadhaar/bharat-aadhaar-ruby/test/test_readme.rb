# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/bharat_aadhaar"

class TestBharatAadhaarReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::BharatAadhaar.validate("2341 2341 2346"))
    assert_equal(true, PublicProjects::BharatAadhaar.valid?("2341 2341 2346"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::BharatAadhaar.validate("\u{a7}341 2341 2346"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "2341 2341 2346"
    assert_nil(PublicProjects::BharatAadhaar.validate(typed))
    assert_equal(true, PublicProjects::BharatAadhaar.valid?(typed))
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

    error = PublicProjects::BharatAadhaar.validate("\u{a7}341 2341 2346")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::BharatAadhaar::Identifier.parse("2341 2341 2346")
    assert_equal("234123412346", number.value)
    assert_equal("234123412346", number.to_s)
    assert_equal("stored 12 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("234123412346", PublicProjects::BharatAadhaar.compact("2341 2341 2346"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["2341 2341 2346", "\u{a7}341 2341 2346", ""]
    assert_equal(["2341 2341 2346"], inputs.select { |value| PublicProjects::BharatAadhaar.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::BharatAadhaar.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::BharatAadhaar::Identifier.parse("\u{a7}341 2341 2346")
      rescue PublicProjects::BharatAadhaar::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::BharatAadhaar.describe(:characters))

    assert_nil(PublicProjects::BharatAadhaar::Identifier.try_parse("\u{a7}341 2341 2346"))
  end
end
