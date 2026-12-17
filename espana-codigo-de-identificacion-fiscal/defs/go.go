// ==== espana-codigo-de-identificacion-fiscal
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Eight digits plus one letter: nine characters (else Length).
	if len(s) != 9 {
		return Length
	}
	// Positions 1-8 must be digits and position 9 a letter (else Structure).
	if !isDigits(s[:8]) || !(s[8] >= 'A' && s[8] <= 'Z') {
		return Structure
	}
	// The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
	// I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
	table := "TRWAGMYFPDXBNJZSQVHLCKE"
	// The eight-digit number modulo 23 picks the letter (always below 23).
	// Position 9 must be that letter; otherwise Checksum.
	if table[number(s[:8])%23] == s[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "99111222J", none)
	expect(t, "99111222M", Checksum)
}
