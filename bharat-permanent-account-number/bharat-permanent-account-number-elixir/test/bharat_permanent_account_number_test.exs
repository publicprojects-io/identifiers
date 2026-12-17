defmodule PublicProjects.BharatPermanentAccountNumberTest do
  use ExUnit.Case, async: true

  import PublicProjects.BharatPermanentAccountNumber
  alias PublicProjects.BharatPermanentAccountNumber

  doctest BharatPermanentAccountNumber

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"ABCPE1234F", :ok},
    {"ABCPE1234", :length},
    {"ABCPE12345", :structure},
    {"ABCXE1234F", :structure},
    {"ABCPE0000F", :structure},
    {"ABCCE1234F", :ok},
    {"§BCPE1234F", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("ABCPE1234F", :ok)
    assert valid?("ABCPE1234F")
    assert {:ok, id} = parse("ABCPE1234F")
    assert to_string(id) == compact("ABCPE1234F")
    assert to_string(id) == "ABCPE1234F"
    assert "#{id}" == "ABCPE1234F"
    assert parse(compact("ABCPE1234F")) == {:ok, id}
    assert parse!("ABCPE1234F") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %BharatPermanentAccountNumber{value: compact(value)}}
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
    chars = String.codepoints("ABCPE1234F")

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
      apply(BharatPermanentAccountNumber, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(BharatPermanentAccountNumber, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§BCPE1234F") == {:error, :characters}
    error = assert_raise BharatPermanentAccountNumber.Error, fn -> parse!("§BCPE1234F") end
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
    expect("ABCPE1234", :length)
    expect("ABCPE12345", :structure)
    expect("ABCXE1234F", :structure)
    expect("ABCPE0000F", :structure)
    expect("ABCCE1234F", :ok)
  end
end
