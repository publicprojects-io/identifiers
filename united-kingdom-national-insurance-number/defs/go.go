// ==== united-kingdom-national-insurance-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Two prefix letters, six digits and one suffix letter: nine characters (else Length).
	if len(s) != 9 {
		return Length
	}
	// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
	// never used because they are easily misread.
	firstOK := func(c byte) bool {
		return c >= 'A' && c <= 'Z' && c != 'D' && c != 'F' && c != 'I' && c != 'Q' && c != 'U' && c != 'V'
	}
	// Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
	// digits. Position 9: the suffix A, B, C or D.
	shape := firstOK(s[0]) &&
		firstOK(s[1]) &&
		s[1] != 'O' &&
		isDigits(s[2:8]) &&
		s[8] >= 'A' && s[8] <= 'D'
	// Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
	// (the last is used for temporary numbers). A bad shape or one of these is Structure.
	if !shape {
		return Structure
	}
	switch s[:2] {
	case "BG", "GB", "KN", "NK", "NT", "TN", "ZZ":
		return Structure
	}
	// There is no check digit, so the shape is all that can be verified.
	return none
}
// TESTS
func TestCoversProseExample(t *testing.T) {
	expect(t, "AB123456A", none)
}
