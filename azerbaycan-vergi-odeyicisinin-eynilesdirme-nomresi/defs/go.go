// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
func validateCompact(s string) ErrorKind {
	// A VOEN is ten digits.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
	// The ninth digit is not checked because its algorithm is not published.
	if s[9] == '1' || s[9] == '2' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "140005742", Length)
	expect(t, "1400057423", Structure)
	expect(t, "1525855852", none)
}
