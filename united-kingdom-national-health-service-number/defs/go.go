// ==== united-kingdom-national-health-service-number
func validateCompact(s string) ErrorKind {
	// Only digits are allowed (else Characters), and exactly ten of them (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
	d := digitsOf(s)
	// Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
	// and keep the remainder modulo 11; the tenth digit is not weighted.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	// The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
	check := 11 - remainder
	if remainder == 0 {
		check = 0
	}
	// A check of 10 cannot be written as one digit, so such numbers are never issued; any
	// other mismatch with the tenth digit is a typing error. Both report Checksum.
	if check == 10 || check != d[9] {
		return Checksum
	}
	// All rules passed.
	return none
}
// TESTS
func TestChecksModulus11AndUnissuedTen(t *testing.T) {
	expect(t, "9434765080", none)
	expect(t, "9434765030", Checksum)
	expect(t, "9434765918", Checksum)
}
