defmodule PublicProjects.ItaliaCodiceFiscaleTest do
  use ExUnit.Case, async: true

  import PublicProjects.ItaliaCodiceFiscale
  alias PublicProjects.ItaliaCodiceFiscale

  doctest ItaliaCodiceFiscale

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"RSSMRA85T10A562S", :ok},
    {"RSSMRA85T10A562T", :checksum},
    {"RSSMRA85F10A562S", :date},
    {"RSSMRA85T32A562S", :date},
    {"1SSMRA85T10A562S", :structure},
    {"RSSMRA85T10A562", :length},
    {"rssmra85t10a562s", :characters},
    {"RSSMRA62B25E205I", :ok},
    {"RSSMRA62B25E205Y", :checksum},
    {"RSSMRA85T50A562W", :ok},
    {"RSSMRA85T10A56NH", :ok},
    {"RSSMRA85G10A562S", :date},
    {"RSSMRA85B70A562S", :date},
    {"RSSMRA85T101562S", :structure},
    {"§SSMRA85T10A562S", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("RSSMRA85T10A562S", :ok)
    assert valid?("RSSMRA85T10A562S")
    assert {:ok, id} = parse("RSSMRA85T10A562S")
    assert to_string(id) == compact("RSSMRA85T10A562S")
    assert to_string(id) == "RSSMRA85T10A562S"
    assert "#{id}" == "RSSMRA85T10A562S"
    assert parse(compact("RSSMRA85T10A562S")) == {:ok, id}
    assert parse!("RSSMRA85T10A562S") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %ItaliaCodiceFiscale{value: compact(value)}}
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
    chars = String.codepoints("RSSMRA85T10A562S")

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
    assert_raise FunctionClauseError, fn -> apply(ItaliaCodiceFiscale, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(ItaliaCodiceFiscale, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§SSMRA85T10A562S") == {:error, :characters}
    error = assert_raise ItaliaCodiceFiscale.Error, fn -> parse!("§SSMRA85T10A562S") end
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
    expect("RSSMRA62B25E205I", :ok)
    expect("RSSMRA62B25E205Y", :checksum)
  end

  test "checks female day and omocodia" do
    expect("RSSMRA85T50A562W", :ok)
    expect("RSSMRA85T10A56NH", :ok)
    expect("RSSMRA85G10A562S", :date)
    expect("RSSMRA85B70A562S", :date)
    expect("RSSMRA85T101562S", :structure)
  end
end
