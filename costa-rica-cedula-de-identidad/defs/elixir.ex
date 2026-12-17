# ==== costa-rica-cedula-de-identidad
defp validate_compact(s) do
  # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
  # (else Length).
  with :ok <- check_digits(s, [9, 10]) do
    # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    # with 0 has no place for its extra digit, so it is a Structure error.
    s =
      cond do
        byte_size(s) != 10 -> s
        :binary.at(s, 0) == ?0 -> binary_part(s, 1, 9)
        true -> nil
      end

    cond do
      s == nil -> {:error, :structure}
      # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
      # is no check digit to apply.
      String.starts_with?(s, "0") -> {:error, :structure}
      true -> :ok
    end
  end
end

defp compact_unchecked(value) do
  # Trim white space as Rust's str trim does (the Unicode White_Space set): leading white
  # space is dropped, then the run of digits and dashes that follows is the dashed-layout
  # candidate, which counts only when nothing but white space comes after it.
  {core, tail} = cr_split_core(cr_trim_leading(value), "")
  # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
  parts = if cr_all_white_space(tail), do: String.split(core, "-"), else: []

  # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
  # at most four digits each (the leading zeros are often omitted when written).
  case parts do
    [p, t, a] ->
      if is_digits(p) and is_digits(t) and is_digits(a) and byte_size(p) == 1 and
           byte_size(t) <= 4 and byte_size(a) <= 4 do
        # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        p <> String.pad_leading(t, 4, "0") <> String.pad_leading(a, 4, "0")
      else
        strip_separators(value)
      end

    # Any other written form: just remove separators and let validate_compact judge it.
    _ ->
      strip_separators(value)
  end
end

# The Unicode White_Space code points, the set Rust's char is_whitespace (and so str trim) uses.
defp cr_white_space?(c) do
  c in 0x09..0x0D or c in [0x20, 0x85, 0xA0, 0x1680] or c in 0x2000..0x200A or
    c in [0x2028, 0x2029, 0x202F, 0x205F, 0x3000]
end

# The value without its leading white space (an invalid UTF-8 byte stops the scan).
defp cr_trim_leading(<<c::utf8, rest::binary>> = value) do
  if cr_white_space?(c), do: cr_trim_leading(rest), else: value
end

defp cr_trim_leading(value), do: value

# Splits off the leading run of digits and dashes: {run, what follows}.
defp cr_split_core(<<b, rest::binary>>, acc) when b in ?0..?9 or b == ?- do
  cr_split_core(rest, acc <> <<b>>)
end

defp cr_split_core(rest, acc), do: {acc, rest}

# True when the binary is nothing but white space (so trimming removes all of it).
defp cr_all_white_space(<<c::utf8, rest::binary>>) do
  cr_white_space?(c) and cr_all_white_space(rest)
end

defp cr_all_white_space(<<>>), do: true
defp cr_all_white_space(_), do: false
# TESTS
test "reads the dashed form" do
  # The dashed form with short parts is zero-padded to nine digits.
  assert compact("1-613-584") == "106130584"
  # That padded form is then accepted.
  expect("1-613-584", :ok)
  # Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
  assert compact("\u{a0}1-613-584\u{3000}") == "106130584"
  expect("\u{a0}1-613-584\u{3000}", :ok)
  expect("\u{1c}1-613-584", :characters)
  expect(<<0xC0, 0xA0>> <> "1-613-584", :characters)
  # The ten-digit form with a leading zero is accepted.
  expect("0106130584", :ok)
  # After the leading zero is dropped, province 0 remains, which does not exist.
  expect("0006130584", :structure)
end

test "covers worked cases" do
  expect("10613058", :length)
end
