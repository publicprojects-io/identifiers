# ==== united-kingdom-national-insurance-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    byte_size(s) != 9 ->
      {:error, :length}

    true ->
      <<b0, b1, _::binary-size(6), b8>> = s
      # A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
      # never used because they are easily misread.
      first_ok = fn c -> c in ?A..?Z and c not in ~c"DFIQUV" end
      # Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
      # digits. Position 9: the suffix A, B, C or D.
      shape =
        first_ok.(b0) and first_ok.(b1) and b1 != ?O and is_digits(binary_part(s, 2, 6)) and
          b8 in ?A..?D

      # Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
      # (the last is used for temporary numbers). A bad shape or one of these is Structure.
      if not shape or binary_part(s, 0, 2) in ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"] do
        {:error, :structure}
      else
        # There is no check digit, so the shape is all that can be verified.
        :ok
      end
  end
end
# TESTS
test "covers prose example" do
  expect("AB123456A", :ok)
end
