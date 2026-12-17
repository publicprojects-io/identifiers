defmodule PublicProjects.MexicoClaveUnicaDeRegistroDePoblacionTest do
  use ExUnit.Case, async: true

  import PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion
  alias PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion

  doctest MexicoClaveUnicaDeRegistroDePoblacion

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"GODE561231HDFRRN00", :ok},
    {"HEGG560427MVZRRL04", :ok},
    {"GODE561231HDFRRN0", :length},
    {"0ODE561231HDFRRN00", :structure},
    {"GODE560231HDFRRN00", :date},
    {"AODE561231HDFRRN00", :checksum},
    {"GODE560229XDFRRN04", :ok},
    {"GODE561231ÑDFRRN00", :structure},
    {"GODE561231ZDFRRN00", :structure},
    {"§ODE561231HDFRRN00", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("GODE561231HDFRRN00", :ok)
    assert valid?("GODE561231HDFRRN00")
    assert {:ok, id} = parse("GODE561231HDFRRN00")
    assert to_string(id) == compact("GODE561231HDFRRN00")
    assert to_string(id) == "GODE561231HDFRRN00"
    assert "#{id}" == "GODE561231HDFRRN00"
    assert parse(compact("GODE561231HDFRRN00")) == {:ok, id}
    assert parse!("GODE561231HDFRRN00") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok ->
          assert parse(value) ==
                   {:ok, %MexicoClaveUnicaDeRegistroDePoblacion{value: compact(value)}}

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
    chars = String.codepoints("GODE561231HDFRRN00")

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
      apply(MexicoClaveUnicaDeRegistroDePoblacion, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(MexicoClaveUnicaDeRegistroDePoblacion, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§ODE561231HDFRRN00") == {:error, :characters}

    error =
      assert_raise MexicoClaveUnicaDeRegistroDePoblacion.Error, fn ->
        parse!("§ODE561231HDFRRN00")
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

  test "covers worked cases" do
    expect("GODE561231HDFRRN0", :length)
    expect("0ODE561231HDFRRN00", :structure)
    expect("GODE560231HDFRRN00", :date)
    expect("AODE561231HDFRRN00", :checksum)
  end

  test "checks sex letter and enye" do
    expect("GODE560229XDFRRN04", :ok)
    expect("GODE561231\u00d1DFRRN00", :structure)
    expect("GODE561231ZDFRRN00", :structure)
  end
end
