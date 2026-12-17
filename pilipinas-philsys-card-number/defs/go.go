// ==== pilipinas-philsys-card-number
func validateCompact(s string) ErrorKind {
	// Format only: sixteen digits. No check digit is applied because none is published.
	return checkDigits(s, 16)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789012", Length)
}
