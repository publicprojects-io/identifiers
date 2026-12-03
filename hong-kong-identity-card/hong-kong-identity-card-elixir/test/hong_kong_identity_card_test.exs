defmodule PublicProjects.HongKongIdentityCardTest do
  use ExUnit.Case, async: true

  import PublicProjects.HongKongIdentityCard
  alias PublicProjects.HongKongIdentityCard

  doctest HongKongIdentityCard

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"A123456(3)", :ok},
    {"A1234563", :ok},
    {"A123456(4)", :checksum},
    {"123456AB(3)", :structure},
    {"A12345(3)", :length},
    {"a123456(3)", :characters},
    {"AB123402(A)", :ok},
    {"A123404(0)", :ok},
    {"ABC12345(6)", :structure},
    {"A123456(B)", :structure},
    {"§123456(3)", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("A123456(3)", :ok)
    assert valid?("A123456(3)")
    assert {:ok, id} = parse("A123456(3)")
    assert to_string(id) == compact("A123456(3)")
    assert to_string(id) == "A1234563"
    assert "#{id}" == "A1234563"
    assert parse(compact("A123456(3)")) == {:ok, id}
    assert parse!("A123456(3)") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %HongKongIdentityCard{value: compact(value)}}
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
    chars = String.codepoints("A123456(3)")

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
    assert_raise FunctionClauseError, fn -> apply(HongKongIdentityCard, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(HongKongIdentityCard, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§123456(3)") == {:error, :characters}
    error = assert_raise HongKongIdentityCard.Error, fn -> parse!("§123456(3)") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "checks one and two letter prefixes" do
    expect("A123456(3)", :ok)
    expect("AB123402(A)", :ok)
    expect("A123404(0)", :ok)
    expect("ABC12345(6)", :structure)
    expect("A123456(B)", :structure)
    expect("A123456(4)", :checksum)
  end
end
