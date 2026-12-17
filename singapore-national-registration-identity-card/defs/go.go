// ==== singapore-national-registration-identity-card
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Prefix letter, seven digits and check letter: nine characters.
	if len(s) != 9 {
		return Length
	}
	b := s
	// Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
	// F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
	// position 9 is a letter. Characters in the wrong places are Structure.
	if !(b[0] == 'S' || b[0] == 'T' || b[0] == 'F' || b[0] == 'G') || !isDigits(s[1:8]) || !(b[8] >= 'A' && b[8] <= 'Z') {
		return Structure
	}
	// The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
	// from the 1900s series (S and F) for the same seven digits.
	offset := 0
	if b[0] == 'T' || b[0] == 'G' {
		offset = 4
	}
	// The seven digits are weighted 2 7 6 5 4 3 2 from the left.
	sum := weightedSum(digitsOf(s[1:8]), []int{2, 7, 6, 5, 4, 3, 2}) + offset
	// The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
	// (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
	table := "XWUTRQPNMLK"
	if b[0] == 'S' || b[0] == 'T' {
		table = "JZIHGFEDCBA"
	}
	// The looked-up letter must equal the ninth character, else Checksum.
	if table[sum%11] == b[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "S1234567", Length)
	expect(t, "01234567D", Structure)
	expect(t, "F1234567D", Checksum)
}
