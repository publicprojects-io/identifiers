// ==== espana-tarjeta-sanitaria-individual
func validateCompact(s string) ErrorKind {
	// Regional layouts differ, so only the character set is common: digits and upper-case
	// letters, else a Characters error.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
	// digit is applied because no common one is published.
	if len(s) >= 8 && len(s) <= 16 {
		return none
	}
	return Length
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00000000000000000000", Length)
}
