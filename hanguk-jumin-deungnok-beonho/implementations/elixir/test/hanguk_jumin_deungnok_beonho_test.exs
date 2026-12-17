defmodule PublicProjects.HangukJuminDeungnokBeonhoTest do
  use ExUnit.Case, async: true

  import PublicProjects.HangukJuminDeungnokBeonho
  alias PublicProjects.HangukJuminDeungnokBeonho

  doctest HangukJuminDeungnokBeonho

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"800101-1234567", :ok},
    {"000229-3000000", :ok},
    {"000229-1000000", :date},
    {"800101123456", :length},
    {"§00101-1234567", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("800101-1234567", :ok)
    assert valid?("800101-1234567")
    assert {:ok, id} = parse("800101-1234567")
    assert to_string(id) == compact("800101-1234567")
    assert to_string(id) == "8001011234567"
    assert "#{id}" == "8001011234567"
    assert parse(compact("800101-1234567")) == {:ok, id}
    assert parse!("800101-1234567") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %HangukJuminDeungnokBeonho{value: compact(value)}}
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
    chars = String.codepoints("800101-1234567")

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
    assert_raise FunctionClauseError, fn -> apply(HangukJuminDeungnokBeonho, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(HangukJuminDeungnokBeonho, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§00101-1234567") == {:error, :characters}
    error = assert_raise HangukJuminDeungnokBeonho.Error, fn -> parse!("§00101-1234567") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "uses the century digit" do
    # Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", :ok)
    # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", :date)
  end

  test "covers worked cases" do
    expect("800101123456", :length)
  end
end
