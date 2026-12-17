// ==== slovenija-emso
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
	d := digitsOf(s)
	// Positions 5-7 are the last three digits of the year of birth.
	yyy := field(s[4:7])
	// Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
	// is 1976).
	year := 1000 + yyy
	if yyy < 100 {
		year = 2000 + yyy
	}
	// Positions 3-4 month and 1-2 day; the full date must exist (else Date).
	if !isCalendarDate(year, field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
	// minus the remainder modulo 11, with 11 written as 0.
	check := 11 - weightedSum(d, []int{7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2})%11
	if check == 11 {
		check = 0
	}
	// A check of 10 cannot be written as one digit, so it is never issued; otherwise the
	// thirteenth digit must match. Both failures are Checksum.
	if check != 10 && check == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksMillenniumYearAndUnissuedTen(t *testing.T) {
	expect(t, "2902000500004", none)
	expect(t, "0101006500030", none)
	expect(t, "0101006500090", Checksum)
	expect(t, "2902900500004", Date)
}
