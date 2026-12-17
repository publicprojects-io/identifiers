// ==== al-kuwayt-al-raqm-al-madani
func validateCompact(s string) ErrorKind {
	// A Civil ID number is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	d := digitsOf(s)
	// The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
	// is a Structure error.
	if d[0] < 2 || d[0] > 3 {
		return Structure
	}
	// Map 2 to 1900 and 3 to 2000.
	century := 1700 + d[0]*100
	// Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
	check := 11 - weightedSum(d, []int{2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2})%11
	// A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
	// digit must equal it. Either failure is Checksum.
	if check < 10 && check == d[11] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "29001150123", Length)
	expect(t, "190011501239", Structure)
	expect(t, "290013501239", Date)
	expect(t, "290011501238", Checksum)
	expect(t, "290011501247", none)
	expect(t, "000000000027", Structure)
}
