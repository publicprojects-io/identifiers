// ==== pakistan-computerized-national-identity-card
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
	// they are a Structure error. There is no check digit to apply.
	if s[0] >= '1' && s[0] <= '7' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "352021234567", Length)
	expect(t, "0520212345671", Structure)
}
