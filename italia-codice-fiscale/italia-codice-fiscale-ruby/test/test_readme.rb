# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/italia_codice_fiscale"

class TestItaliaCodiceFiscaleReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::ItaliaCodiceFiscale.validate("RSSMRA85T10A562S"))
    assert_equal(true, PublicProjects::ItaliaCodiceFiscale.valid?("RSSMRA85T10A562S"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::ItaliaCodiceFiscale.validate("\u{a7}SSMRA85T10A562S"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "RSSMRA85T10A562S"
    assert_nil(PublicProjects::ItaliaCodiceFiscale.validate(typed))
    assert_equal(true, PublicProjects::ItaliaCodiceFiscale.valid?(typed))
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

    error = PublicProjects::ItaliaCodiceFiscale.validate("\u{a7}SSMRA85T10A562S")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::ItaliaCodiceFiscale::Identifier.parse("RSSMRA85T10A562S")
    assert_equal("RSSMRA85T10A562S", number.value)
    assert_equal("RSSMRA85T10A562S", number.to_s)
    assert_equal("stored 16 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("RSSMRA85T10A562S", PublicProjects::ItaliaCodiceFiscale.compact("RSSMRA85T10A562S"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["RSSMRA85T10A562S", "\u{a7}SSMRA85T10A562S", ""]
    assert_equal(["RSSMRA85T10A562S"], inputs.select { |value| PublicProjects::ItaliaCodiceFiscale.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::ItaliaCodiceFiscale.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::ItaliaCodiceFiscale::Identifier.parse("\u{a7}SSMRA85T10A562S")
      rescue PublicProjects::ItaliaCodiceFiscale::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::ItaliaCodiceFiscale.describe(:characters))

    assert_nil(PublicProjects::ItaliaCodiceFiscale::Identifier.try_parse("\u{a7}SSMRA85T10A562S"))
  end
end
