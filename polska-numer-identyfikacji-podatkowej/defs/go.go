// ==== polska-numer-identyfikacji-podatkowej
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
	d := digitsOf(s)
	// The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
	remainder := weightedSum(d, []int{6, 5, 7, 2, 3, 4, 5, 6, 7}) % 11
	// The remainder is the check digit; 10 cannot be one digit, so such numbers are never
	// issued. A mismatch or a 10 is Checksum.
	if remainder != 10 && remainder == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0234563218", Checksum)
}
