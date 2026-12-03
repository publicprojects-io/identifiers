defmodule PublicProjects.BelgiqueNumeroDeRegistreNationalTest do
  use ExUnit.Case, async: true

  import PublicProjects.BelgiqueNumeroDeRegistreNational
  alias PublicProjects.BelgiqueNumeroDeRegistreNational

  doctest BelgiqueNumeroDeRegistreNational

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"85.07.30-033.28", :ok},
    {"85.07.30-033.29", :checksum},
    {"85.19.30-033.28", :date},
    {"85.07.32-033.28", :date},
    {"85.07.30-000.28", :structure},
    {"85.07.30-033.2", :length},
    {"85.07.30-033.2x", :characters},
    {"20.01.01-001.37", :ok},
    {"00.01.01-001.05", :ok},
    {"85.27.30-033.71", :ok},
    {"85.47.30-033.17", :ok},
    {"85.00.00-001.38", :ok},
    {"85.13.01-001.00", :date},
    {"85.07.30-000.61", :structure},
    {"§5.07.30-033.28", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("85.07.30-033.28", :ok)
    assert valid?("85.07.30-033.28")
    assert {:ok, id} = parse("85.07.30-033.28")
    assert to_string(id) == compact("85.07.30-033.28")
    assert to_string(id) == "85073003328"
    assert "#{id}" == "85073003328"
    assert parse(compact("85.07.30-033.28")) == {:ok, id}
    assert parse!("85.07.30-033.28") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok ->
          assert parse(value) == {:ok, %BelgiqueNumeroDeRegistreNational{value: compact(value)}}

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
    chars = String.codepoints("85.07.30-033.28")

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
      apply(BelgiqueNumeroDeRegistreNational, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(BelgiqueNumeroDeRegistreNational, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§5.07.30-033.28") == {:error, :characters}

    error =
      assert_raise BelgiqueNumeroDeRegistreNational.Error, fn -> parse!("§5.07.30-033.28") end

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
    expect("20.01.01-001.37", :ok)
  end

  test "checks century bis months and serial" do
    expect("00.01.01-001.05", :ok)
    expect("85.27.30-033.71", :ok)
    expect("85.47.30-033.17", :ok)
    expect("85.00.00-001.38", :ok)
    expect("85.13.01-001.00", :date)
    expect("85.07.30-000.61", :structure)
    expect("85.07.30-033.29", :checksum)
  end
end
