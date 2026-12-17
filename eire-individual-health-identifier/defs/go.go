// ==== eire-individual-health-identifier
func validateCompact(s string) ErrorKind {
	// Format only: ten digits. No check digit is applied because the HSE publishes none.
	return checkDigits(s, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789", Length)
}
