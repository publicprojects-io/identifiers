// ==== latvija-personas-kods
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// New-style codes start with 32 and are otherwise random: no date and no check digit,
	// so nothing more can be verified.
	if s[:2] == "32" {
		return none
	}
	// Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
	d := digitsOf(s)
	// Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
	if d[6] > 2 {
		return Structure
	}
	// 0 is the 1800s, 1 the 1900s, 2 the 2000s.
	century := 1800 + d[6]*100
	// Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[4:6]), field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Weighted sum of the first ten digits (date, century digit and serial) with the fixed
	// weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
	sum := weightedSum(d, []int{1, 6, 3, 7, 9, 10, 5, 8, 4, 2})
	// The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
	// The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder is
	// just safe.
	check := ((1101-sum)%11 + 11) % 11 % 10
	// The eleventh digit must match; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksModernPrefixAndLegacyCentury(t *testing.T) {
	expect(t, "32009999999", none)
	expect(t, "290200-20017", none)
	expect(t, "290200-00017", Date)
	expect(t, "161175-39997", Structure)
	expect(t, "161175-19998", Checksum)
}
