// ==== australia-individual-healthcare-identifier
func validateCompact(s string) ErrorKind {
	// An IHI is sixteen digits, in the same format as a card number.
	if e := checkDigits(s, 16); e != none {
		return e
	}
	// 80036 is the Australian healthcare issuer prefix and the following 0 marks an
	// individual (providers and organisations use 1 and 2); any other start is Structure.
	if s[:6] != "800360" {
		return Structure
	}
	// The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "800360876543210", Length)
	expect(t, "0003608765432109", Structure)
	expect(t, "8003600765432109", Checksum)
}
