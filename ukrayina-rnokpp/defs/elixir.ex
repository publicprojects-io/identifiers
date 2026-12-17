# ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
defp validate_compact(s) do
  # The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
  # 31 December 1899 (the birth date), but that is not checked here.
  with :ok <- check_digits(s, [10]) do
    # Signed integers, because the first weight is negative (Elixir integers already are).
    d = digits_of(s)
    # The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    sum = weighted_sum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    # Integer.mod (Rust rem_euclid) keeps the remainder in 0 to 10 even for a negative sum; then
    # modulo 10 turns 10 into 0. The result must equal the tenth digit, else Checksum.
    if rem(Integer.mod(sum, 11), 10) == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("300632185", :length)
  expect("0006321856", :checksum)
end
