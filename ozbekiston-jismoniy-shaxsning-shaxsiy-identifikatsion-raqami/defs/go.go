// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), fourteen of them (else Length).
	if e := checkDigits(s, 14); e != none {
		return e
	}
	// Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
	// other values are a Structure error. No check digit is applied because none is published.
	if s[0] >= '1' && s[0] <= '6' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "3123456789012", Length)
	expect(t, "01234567890123", Structure)
}
