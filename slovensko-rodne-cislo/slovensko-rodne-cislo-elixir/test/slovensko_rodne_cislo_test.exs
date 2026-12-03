defmodule PublicProjects.SlovenskoRodneCisloTest do
  use ExUnit.Case, async: true

  import PublicProjects.SlovenskoRodneCislo
  alias PublicProjects.SlovenskoRodneCislo

  doctest SlovenskoRodneCislo

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"736028/5163", :ok},
    {"710319/2745", :ok},
    {"535319/123", :ok},
    {"710319/2746", :checksum},
    {"711319/2745", :date},
    {"710319/123", :structure},
    {"71031927", :length},
    {"530101/123", :ok},
    {"540101/123", :structure},
    {"047101/0012", :ok},
    {"800101/0040", :ok},
    {"010229/0016", :date},
    {"736028/5164", :checksum},
    {"§36028/5163", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("736028/5163", :ok)
    assert valid?("736028/5163")
    assert {:ok, id} = parse("736028/5163")
    assert to_string(id) == compact("736028/5163")
    assert to_string(id) == "7360285163"
    assert "#{id}" == "7360285163"
    assert parse(compact("736028/5163")) == {:ok, id}
    assert parse!("736028/5163") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok -> assert parse(value) == {:ok, %SlovenskoRodneCislo{value: compact(value)}}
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
    chars = String.codepoints("736028/5163")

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
    assert_raise FunctionClauseError, fn -> apply(SlovenskoRodneCislo, :validate, [nil]) end
    assert_raise FunctionClauseError, fn -> apply(SlovenskoRodneCislo, :compact, [123]) end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§36028/5163") == {:error, :characters}
    error = assert_raise SlovenskoRodneCislo.Error, fn -> parse!("§36028/5163") end
    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

  test "checks nine digit overflow month and mod11" do
    expect("530101/123", :ok)
    expect("540101/123", :structure)
    expect("047101/0012", :ok)
    expect("800101/0040", :ok)
    expect("010229/0016", :date)
    expect("736028/5164", :checksum)
  end
end
