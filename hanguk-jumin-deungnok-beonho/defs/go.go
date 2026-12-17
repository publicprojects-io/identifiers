// ==== hanguk-jumin-deungnok-beonho
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
	// 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
	century := 2000
	switch s[6] {
	case '9', '0':
		century = 1800
	case '1', '2', '5', '6':
		century = 1900
	}
	// Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
	// must exist, else a Date error. The legacy check digit is not applied because numbers
	// issued since October 2020 no longer satisfy it.
	if isCalendarDate(century+field(s[0:2]), field(s[2:4]), field(s[4:6])) {
		return none
	}
	return Date
}
// TESTS
func TestUsesTheCenturyDigit(t *testing.T) {
	// Century digit 3 means 2000, a leap year, so 29 February exists.
	expect(t, "000229-3000000", none)
	// Century digit 1 means 1900, not a leap year, so 29 February does not exist.
	expect(t, "000229-1000000", Date)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "800101123456", Length)
}
