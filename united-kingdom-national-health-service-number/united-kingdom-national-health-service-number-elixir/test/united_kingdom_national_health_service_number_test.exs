defmodule PublicProjects.UnitedKingdomNationalHealthServiceNumberTest do
  use ExUnit.Case, async: true

  import PublicProjects.UnitedKingdomNationalHealthServiceNumber
  alias PublicProjects.UnitedKingdomNationalHealthServiceNumber

  doctest UnitedKingdomNationalHealthServiceNumber

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"943 476 5919", :ok},
    {"9434765919", :ok},
    {"943 476 5900", :ok},
    {"999 999 9999", :ok},
    {"943 476 5918", :checksum},
    {"943 476 5960", :checksum},
    {"943 476 591", :length},
    {"943 476 59190", :length},
    {"943 476 591X", :characters},
    {"", :characters},
    {"9434765080", :ok},
    {"9434765030", :checksum},
    {"9434765918", :checksum},
    {"§43 476 5919", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("943 476 5919", :ok)
    assert valid?("943 476 5919")
    assert {:ok, id} = parse("943 476 5919")
    assert to_string(id) == compact("943 476 5919")
    assert to_string(id) == "9434765919"
    assert "#{id}" == "9434765919"
    assert parse(compact("943 476 5919")) == {:ok, id}
    assert parse!("943 476 5919") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok ->
          assert parse(value) ==
                   {:ok, %UnitedKingdomNationalHealthServiceNumber{value: compact(value)}}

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
    chars = String.codepoints("943 476 5919")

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
      apply(UnitedKingdomNationalHealthServiceNumber, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(UnitedKingdomNationalHealthServiceNumber, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§43 476 5919") == {:error, :characters}

    error =
      assert_raise UnitedKingdomNationalHealthServiceNumber.Error, fn ->
        parse!("§43 476 5919")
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

  test "checks modulus11 and unissued ten" do
    expect("9434765080", :ok)
    expect("9434765030", :checksum)
    expect("9434765918", :checksum)
  end
end
