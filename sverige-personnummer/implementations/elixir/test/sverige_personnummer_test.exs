defmodule PublicProjects.SverigePersonnummerTest do
  use ExUnit.Case, async: true

  import PublicProjects.SverigePersonnummer
  alias PublicProjects.SverigePersonnummer

  doctest SverigePersonnummer

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"811218-9876", :ok},
    {"811228-9874", :ok},
    {"19811228-9874", :ok},
    {"198112289874", :ok},
    {"198102909874", :date},
    {"811228-9875", :checksum},
    {"19810230-9874", :date},
    {"811228-987", :length},
    {"81122x-9874", :characters},
    {"811218+9876", :ok},
    {"811278-9873", :ok},
    {"20000229-2399", :ok},
    {"19000229-2399", :date},
    {"19811218-9877", :checksum},
    {"§11218-9876", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("811218-9876", :ok)
    assert valid?("811218-9876")
    assert {:ok, id} = parse("811218-9876")
    assert to_string(id) == compact("811218-9876")
    assert to_string(id) == "8112189876"
    assert "#{id}" == "8112189876"
    assert parse(compact("811218-9876")) == {:ok, id}
    assert parse!("811218-9876") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %SverigePersonnummer{value: compact(value)}}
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
    chars = String.codepoints("811218-9876")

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
    assert_raise FunctionClauseError, fn -> apply(SverigePersonnummer, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(SverigePersonnummer, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§11218-9876") == {:error, :characters}
    error = assert_raise SverigePersonnummer.Error, fn -> parse!("§11218-9876") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "checks plus coordination and leap years" do
    expect("811218+9876", :ok)
    expect("811278-9873", :ok)
    expect("20000229-2399", :ok)
    expect("19000229-2399", :date)
    expect("19811218-9877", :checksum)
  end
end
