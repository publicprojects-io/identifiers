// ==== nederland-burgerservice-nummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Signed digit values, because the last digit has a negative weight.
	d := digitsOf(s)
	// The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
	// ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
	sum := weightedSum(d, []int{9, 8, 7, 6, 5, 4, 3, 2, -1})
	// The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
	// issued. Either failure is Checksum.
	if sum%11 == 0 && sum != 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksElfproefAndRejectsAllZeros(t *testing.T) {
	expect(t, "111222333", none)
	expect(t, "000000000", Checksum)
	expect(t, "111222334", Checksum)
}
