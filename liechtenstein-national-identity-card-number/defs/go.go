// ==== liechtenstein-national-identity-card-number
func validateCompact(s string) ErrorKind {
	// Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
	// The error reported is the one from the 2+9 attempt. No check digit is published.
	if lettersThenDigits(s, 2, 8) == none {
		return none
	}
	return lettersThenDigits(s, 2, 9)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "ID0221435860", Length)
	expect(t, "0D022143586", Structure)
}
