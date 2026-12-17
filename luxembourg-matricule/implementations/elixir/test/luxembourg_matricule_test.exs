defmodule PublicProjects.LuxembourgMatriculeTest do
  use ExUnit.Case, async: true

  import PublicProjects.LuxembourgMatricule
  alias PublicProjects.LuxembourgMatricule

  doctest LuxembourgMatricule

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"1893 1201 05732", :ok},
    {"1893120105742", :checksum},
    {"1893120105733", :checksum},
    {"1893130105732", :date},
    {"189312010573", :length},
    {"§893 1201 05732", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("1893 1201 05732", :ok)
    assert valid?("1893 1201 05732")
    assert {:ok, id} = parse("1893 1201 05732")
    assert to_string(id) == compact("1893 1201 05732")
    assert to_string(id) == "1893120105732"
    assert "#{id}" == "1893120105732"
    assert parse(compact("1893 1201 05732")) == {:ok, id}
    assert parse!("1893 1201 05732") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %LuxembourgMatricule{value: compact(value)}}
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
    chars = String.codepoints("1893 1201 05732")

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
    assert_raise FunctionClauseError, fn -> apply(LuxembourgMatricule, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(LuxembourgMatricule, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§893 1201 05732") == {:error, :characters}
    error = assert_raise LuxembourgMatricule.Error, fn -> parse!("§893 1201 05732") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "rejects each check digit" do
    # The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", :checksum)
    # The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", :checksum)
    # Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", :date)
  end

  test "covers worked cases" do
    expect("189312010573", :length)
  end
end
