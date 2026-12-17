// ==== colombia-cedula-de-ciudadania
func validateCompact(s string) ErrorKind {
	// Format only: 6 to 10 digits once the dots are removed. There is no check digit.
	return checkDigits(s, 6, 7, 8, 9, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "10203040500", Length)
}
