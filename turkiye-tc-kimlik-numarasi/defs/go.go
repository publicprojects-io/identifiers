// ==== turkiye-tc-kimlik-numarasi
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Numbers are never issued with a leading zero (Structure).
	if s[0] == '0' {
		return Structure
	}
	// Signed digit values, because the first check subtracts and can go negative.
	d := digitsOf(s)
	// Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
	odd := d[0] + d[2] + d[4] + d[6] + d[8]
	// Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
	even := d[1] + d[3] + d[5] + d[7]
	// First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
	// The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
	if ((odd*7-even)%10+10)%10 != d[9] {
		return Checksum
	}
	// Second check digit (position 11): the last digit of the sum of the first ten digits.
	total := 0
	for _, n := range d[:10] {
		total += n
	}
	if total%10 == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00000000146", Structure)
	expect(t, "20000000146", Checksum)
}
