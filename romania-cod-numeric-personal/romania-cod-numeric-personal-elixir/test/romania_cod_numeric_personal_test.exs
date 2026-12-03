defmodule PublicProjects.RomaniaCodNumericPersonalTest do
  use ExUnit.Case, async: true

  import PublicProjects.RomaniaCodNumericPersonal
  alias PublicProjects.RomaniaCodNumericPersonal

  doctest RomaniaCodNumericPersonal

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"1800101221144", :ok},
    {"1800101221145", :checksum},
    {"1800101991144", :structure},
    {"1800231221144", :date},
    {"180010122114", :length},
    {"180010122114x", :characters},
    {"5000229510010", :ok},
    {"7990229010012", :ok},
    {"1800101010041", :ok},
    {"0800101221144", :structure},
    {"1800101471144", :structure},
    {"3000229010010", :date},
    {"§800101221144", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("1800101221144", :ok)
    assert valid?("1800101221144")
    assert {:ok, id} = parse("1800101221144")
    assert to_string(id) == compact("1800101221144")
    assert to_string(id) == "1800101221144"
    assert "#{id}" == "1800101221144"
    assert parse(compact("1800101221144")) == {:ok, id}
    assert parse!("1800101221144") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %RomaniaCodNumericPersonal{value: compact(value)}}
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
    chars = String.codepoints("1800101221144")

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
    assert_raise FunctionClauseError, fn -> apply(RomaniaCodNumericPersonal, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(RomaniaCodNumericPersonal, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§800101221144") == {:error, :characters}
    error = assert_raise RomaniaCodNumericPersonal.Error, fn -> parse!("§800101221144") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "checks counties foreigners and remainder ten" do
    expect("5000229510010", :ok)
    expect("7990229010012", :ok)
    expect("1800101010041", :ok)
    expect("0800101221144", :structure)
    expect("1800101471144", :structure)
    expect("3000229010010", :date)
    expect("1800101221145", :checksum)
  end
end
