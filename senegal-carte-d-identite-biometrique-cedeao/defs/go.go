// ==== senegal-carte-d-identite-biometrique-cedeao
func validateCompact(s string) ErrorKind {
	// A card number is seventeen digits.
	if e := checkDigits(s, 17); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
	if isCalendarDate(field(s[3:7]), field(s[7:9]), field(s[9:11])) {
		return none
	}
	return Date
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1011980011512345", Length)
	expect(t, "30119800115123456", Structure)
	expect(t, "10119800230123456", Date)
	expect(t, "21420000229000011", none)
}
