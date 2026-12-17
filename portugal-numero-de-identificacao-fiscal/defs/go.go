// ==== portugal-numero-de-identificacao-fiscal
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Digit values: d[0..8] the number, d[8] the check digit.
	d := digitsOf(s)
	// Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
	// remainder modulo 11, so 1 to 11.
	check := 11 - weightedSum(d, []int{9, 8, 7, 6, 5, 4, 3, 2})%11
	// 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
	// must match; otherwise Checksum.
	if check >= 10 {
		check = 0
	}
	if check == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksTenAndElevenMapToZero(t *testing.T) {
	expect(t, "123456789", none)
	expect(t, "200000080", none)
	expect(t, "200000020", none)
	expect(t, "123456780", Checksum)
}
