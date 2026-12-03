defmodule PublicProjects.CostaRicaCedulaDeIdentidadTest do
  use ExUnit.Case, async: true

  import PublicProjects.CostaRicaCedulaDeIdentidad
  alias PublicProjects.CostaRicaCedulaDeIdentidad

  doctest CostaRicaCedulaDeIdentidad

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"1-0613-0584", :ok},
    {"1-613-584", :ok},
    {"0106130584", :ok},
    {"0006130584", :structure},
    {"10613058", :length},
    {"§-0613-0584", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("1-0613-0584", :ok)
    assert valid?("1-0613-0584")
    assert {:ok, id} = parse("1-0613-0584")
    assert to_string(id) == compact("1-0613-0584")
    assert to_string(id) == "106130584"
    assert "#{id}" == "106130584"
    assert parse(compact("1-0613-0584")) == {:ok, id}
    assert parse!("1-0613-0584") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %CostaRicaCedulaDeIdentidad{value: compact(value)}}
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
    chars = String.codepoints("1-0613-0584")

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
      apply(CostaRicaCedulaDeIdentidad, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn -> apply(CostaRicaCedulaDeIdentidad, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§-0613-0584") == {:error, :characters}
    error = assert_raise CostaRicaCedulaDeIdentidad.Error, fn -> parse!("§-0613-0584") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "reads the dashed form" do
    # The dashed form with short parts is zero-padded to nine digits.
    assert compact("1-613-584") == "106130584"
    # That padded form is then accepted.
    expect("1-613-584", :ok)
    # Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
    assert compact("\u{a0}1-613-584\u{3000}") == "106130584"
    expect("\u{a0}1-613-584\u{3000}", :ok)
    expect("\u{1c}1-613-584", :characters)
    expect(<<0xC0, 0xA0>> <> "1-613-584", :characters)
    # The ten-digit form with a leading zero is accepted.
    expect("0106130584", :ok)
    # After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", :structure)
  end

  test "covers worked cases" do
    expect("10613058", :length)
  end
end
