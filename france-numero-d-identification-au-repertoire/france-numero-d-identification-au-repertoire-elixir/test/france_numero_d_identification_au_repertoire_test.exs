defmodule PublicProjects.FranceNumeroDIdentificationAuRepertoireTest do
  use ExUnit.Case, async: true

  import PublicProjects.FranceNumeroDIdentificationAuRepertoire
  alias PublicProjects.FranceNumeroDIdentificationAuRepertoire

  doctest FranceNumeroDIdentificationAuRepertoire

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"2 55 08 14 168 025 38", :ok},
    {"185072C12345600", :characters},
    {"1850775123456", :length},
    {"1850775123456x1", :characters},
    {"A55081416802538", :structure},
    {"055081416802538", :checksum},
    {"§ 55 08 14 168 025 38", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("2 55 08 14 168 025 38", :ok)
    assert valid?("2 55 08 14 168 025 38")
    assert {:ok, id} = parse("2 55 08 14 168 025 38")
    assert to_string(id) == compact("2 55 08 14 168 025 38")
    assert to_string(id) == "255081416802538"
    assert "#{id}" == "255081416802538"
    assert parse(compact("2 55 08 14 168 025 38")) == {:ok, id}
    assert parse!("2 55 08 14 168 025 38") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok ->
          assert parse(value) ==
                   {:ok, %FranceNumeroDIdentificationAuRepertoire{value: compact(value)}}

        kind ->
          assert parse(value) == {:error, kind}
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
    chars = String.codepoints("2 55 08 14 168 025 38")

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
    assert_raise FunctionClauseError, fn ->
      apply(FranceNumeroDIdentificationAuRepertoire, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(FranceNumeroDIdentificationAuRepertoire, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§ 55 08 14 168 025 38") == {:error, :characters}

    error =
      assert_raise FranceNumeroDIdentificationAuRepertoire.Error, fn ->
        parse!("§ 55 08 14 168 025 38")
      end

    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "covers worked cases" do
    expect("A55081416802538", :structure)
    expect("055081416802538", :checksum)
  end
end
