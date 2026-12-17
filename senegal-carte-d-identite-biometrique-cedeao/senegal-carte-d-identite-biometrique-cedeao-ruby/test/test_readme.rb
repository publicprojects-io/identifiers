# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/senegal_carte_d_identite_biometrique_cedeao"

class TestSenegalCarteDIdentiteBiometriqueCedeaoReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("1 01 19800115 12345 6"))
    assert_equal(true, PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?("1 01 19800115 12345 6"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("\u{a7} 01 19800115 12345 6"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "1 01 19800115 12345 6"
    assert_nil(PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate(typed))
    assert_equal(true, PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?(typed))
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

    error = PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate("\u{a7} 01 19800115 12345 6")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.parse("1 01 19800115 12345 6")
    assert_equal("10119800115123456", number.value)
    assert_equal("10119800115123456", number.to_s)
    assert_equal("stored 17 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("10119800115123456", PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["1 01 19800115 12345 6", "\u{a7} 01 19800115 12345 6", ""]
    assert_equal(["1 01 19800115 12345 6"], inputs.select { |value| PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.parse("\u{a7} 01 19800115 12345 6")
      rescue PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao.describe(:characters))

    assert_nil(PublicProjects::SenegalCarteDIdentiteBiometriqueCedeao::Identifier.try_parse("\u{a7} 01 19800115 12345 6"))
  end
end
