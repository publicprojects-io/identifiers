// ==== lietuva-asmens-kodas
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
	d := digitsOf(s)
	// The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
	if d[0] < 1 || d[0] > 6 {
		return Structure
	}
	// 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
	century := 1800 + (d[0]-1)/2*100
	// Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
	check := weightedSum(d, []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11
	// A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
	if check == 10 {
		check = weightedSum(d, []int{3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11
		// If that is 10 as well, the check digit is 0.
		if check == 10 {
			check = 0
		}
	}
	// The eleventh digit must match; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "03309240064", Structure)
	expect(t, "33319240064", Date)
	expect(t, "13309240064", Checksum)
}
