// ==== lietuva-pasas
func validateCompact(s string) ErrorKind {
	// Format only: eight digits. No check digit is applied because none is published.
	return checkDigits(s, 8)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567", Length)
}
