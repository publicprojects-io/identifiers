// ==== libya-al-raqm-al-watani
func validateCompact(s string) ErrorKind {
	// A national number is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
	// check digit is not checked because its algorithm is not published.
	if year := field(s[1:5]); year >= 1900 && year <= 2099 {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "11980001234", Length)
	expect(t, "319800012345", Structure)
	expect(t, "118800012345", Structure)
	expect(t, "220050012345", none)
}
