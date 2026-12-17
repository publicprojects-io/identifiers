// ==== qatar-al-raqm-al-shakhsi
func validateCompact(s string) ErrorKind {
	// A QID is eleven digits.
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// The first digit is the century of birth: 2 or 3; anything else is Structure.
	if s[0] == '2' || s[0] == '3' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "2856341234", Length)
	expect(t, "18563412345", Structure)
}
