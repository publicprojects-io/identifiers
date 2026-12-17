defmodule PublicProjects.AlbaCommunityHealthIndexTest do
  use ExUnit.Case, async: true

  import PublicProjects.AlbaCommunityHealthIndex
  alias PublicProjects.AlbaCommunityHealthIndex

  doctest AlbaCommunityHealthIndex

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"010180 1238", :ok},
    {"0101801239", :checksum},
    {"3201801238", :date},
    {"010101001", :length},
    {"§10180 1238", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("010180 1238", :ok)
    assert valid?("010180 1238")
    assert {:ok, id} = parse("010180 1238")
    assert to_string(id) == compact("010180 1238")
    assert to_string(id) == "0101801238"
    assert "#{id}" == "0101801238"
    assert parse(compact("010180 1238")) == {:ok, id}
    assert parse!("010180 1238") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %AlbaCommunityHealthIndex{value: compact(value)}}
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
    chars = String.codepoints("010180 1238")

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
    assert_raise FunctionClauseError, fn -> apply(AlbaCommunityHealthIndex, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(AlbaCommunityHealthIndex, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§10180 1238") == {:error, :characters}
    error = assert_raise AlbaCommunityHealthIndex.Error, fn -> parse!("§10180 1238") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "rejects wrong check and bad date" do
    # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", :checksum)
    # Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", :date)
    # Nine digits is one short of the required ten.
    expect("010101001", :length)
  end
end
