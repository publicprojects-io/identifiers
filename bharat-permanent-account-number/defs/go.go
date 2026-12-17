// ==== bharat-permanent-account-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A PAN is exactly ten characters.
	if len(s) != 10 {
		return Length
	}
	// Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
	if !(isUpper(s[:5]) && isDigits(s[5:9]) && isUpper(s[9:])) {
		return Structure
	}
	// Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
	// Either failure is Structure. The check letter is not checked.
	switch s[3] {
	case 'A', 'B', 'C', 'F', 'G', 'H', 'J', 'L', 'P', 'T':
	default:
		return Structure
	}
	if field(s[5:9]) != 0 {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "ABCPE1234", Length)
	expect(t, "ABCPE12345", Structure)
	expect(t, "ABCXE1234F", Structure)
	expect(t, "ABCPE0000F", Structure)
	expect(t, "ABCCE1234F", none)
}
