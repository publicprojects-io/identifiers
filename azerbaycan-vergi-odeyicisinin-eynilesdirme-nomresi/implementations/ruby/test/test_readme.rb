# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi"

class TestAzerbaycanVergiOdeyicisininEynilesdirmeNomresiReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("1400057421"))
    assert_equal(true, PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?("1400057421"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("\u{a7}400057421"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "1400057421"
    assert_nil(PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(typed))
    assert_equal(true, PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?(typed))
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

    error = PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate("\u{a7}400057421")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.parse("1400057421")
    assert_equal("1400057421", number.value)
    assert_equal("1400057421", number.to_s)
    assert_equal("stored 10 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("1400057421", PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.compact("1400057421"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["1400057421", "\u{a7}400057421", ""]
    assert_equal(["1400057421"], inputs.select { |value| PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.parse("\u{a7}400057421")
      rescue PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.describe(:characters))

    assert_nil(PublicProjects::AzerbaycanVergiOdeyicisininEynilesdirmeNomresi::Identifier.try_parse("\u{a7}400057421"))
  end
end
