// ==== iran-kod-e-melli
func validateCompact(s string) ErrorKind {
	// A national code is ten digits (the first three identify the issuing office).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
	// common placeholder input, so ten identical digits are rejected as Structure.
	same := true
	for i := 0; i < len(s); i++ {
		if s[i] != s[0] {
			same = false
		}
	}
	if same {
		return Structure
	}
	d := digitsOf(s)
	// The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	// A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
	check := 11 - remainder
	if remainder < 2 {
		check = remainder
	}
	// The tenth digit must equal the computed check, else Checksum.
	if check == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksRepeatedDigitsAndLowRemainders(t *testing.T) {
	expect(t, "0499370899", none)
	expect(t, "0499370090", none)
	expect(t, "0499370041", none)
	expect(t, "1111111111", Structure)
	expect(t, "0499370890", Checksum)
}
