// ==== uganda-national-identification-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A NIN is exactly fourteen characters.
	if len(s) != 14 {
		return Length
	}
	// Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
	// is Structure.
	if isUpper(s[:2]) && isDigits(s[2:10]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "CM90123456ABC", Length)
	expect(t, "C190123456ABCD", Structure)
	expect(t, "CM9012345AABCD", Structure)
	expect(t, "CF85012345678X", none)
}
