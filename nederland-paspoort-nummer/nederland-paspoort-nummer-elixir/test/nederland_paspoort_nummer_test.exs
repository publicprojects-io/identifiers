defmodule PublicProjects.NederlandPaspoortNummerTest do
  use ExUnit.Case, async: true

  import PublicProjects.NederlandPaspoortNummer
  alias PublicProjects.NederlandPaspoortNummer

  doctest NederlandPaspoortNummer

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"SPECI2014", :ok},
    {"SPOCI2014", :structure},
    {"S1ECI2014", :structure},
    {"SPECI201X", :structure},
    {"SPECI201", :length},
    {"§PECI2014", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("SPECI2014", :ok)
    assert valid?("SPECI2014")
    assert {:ok, id} = parse("SPECI2014")
    assert to_string(id) == compact("SPECI2014")
    assert to_string(id) == "SPECI2014"
    assert "#{id}" == "SPECI2014"
    assert parse(compact("SPECI2014")) == {:ok, id}
    assert parse!("SPECI2014") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %NederlandPaspoortNummer{value: compact(value)}}
        kind -> assert parse(value) == {:error, kind}
      end
    end
  end

  test "compact is idempotent" do
    for {value, want} <- @worked do
      once = compact(value)
      assert compact(once) == once
      expect(once, want)
    end
  end

  test "validation is total" do
    chars = String.codepoints("SPECI2014")

    for i <- 0..(length(chars) - 1), r <- ["é", "€", "𝟘", <<0>>, "a", "Z", "-", " "] do
      value = chars |> List.replace_at(i, r) |> Enum.join()
      assert validate(value) == :ok or match?({:error, _}, validate(value))
      assert is_binary(compact(value))
    end

    for i <- 0..(length(chars) - 2)//1, r <- ["é", "ß", "Ñ", "𝟘"] do
      value = Enum.join(Enum.take(chars, i)) <> r <> Enum.join(Enum.drop(chars, i + 2))
      assert validate(value) == :ok or match?({:error, _}, validate(value))
    end

    for n <- 0..39, c <- ["0", "9", "A", "é", "€", "§"] do
      value = String.duplicate(c, n)
      assert validate(value) == :ok or match?({:error, _}, validate(value))
    end

    # An invalid UTF-8 binary is a binary too.
    assert match?({:error, _}, validate(<<0xFF, 0xFE>>))
  end

  test "a non-binary argument is a FunctionClauseError" do
    assert_raise FunctionClauseError, fn -> apply(NederlandPaspoortNummer, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(NederlandPaspoortNummer, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§PECI2014") == {:error, :characters}
    error = assert_raise NederlandPaspoortNummer.Error, fn -> parse!("§PECI2014") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "rejects the letter o" do
    # The letter O is never used in a document number.
    expect("SPOCI2014", :structure)
    # The second character must be a letter, not a digit.
    expect("S1ECI2014", :structure)
    # The last character must be a digit.
    expect("SPECI201X", :structure)
  end

  test "covers worked cases" do
    expect("SPECI201", :length)
  end
end
