// ==== magyarorszag-taj-szam
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Digit values: d[0..8] the serial, d[8] the check digit.
	d := digitsOf(s)
	// Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
	// must equal the ninth digit, otherwise Checksum.
	if weightedSum(d, []int{3, 7, 3, 7, 3, 7, 3, 7})%10 == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksAlternatingThreeSevenWeights(t *testing.T) {
	expect(t, "111 111 110", none)
	expect(t, "123 456 788", none)
	expect(t, "111 111 111", Checksum)
}
