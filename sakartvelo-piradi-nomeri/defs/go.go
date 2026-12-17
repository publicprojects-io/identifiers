// ==== sakartvelo-piradi-nomeri
func validateCompact(s string) ErrorKind {
	// Format only: eleven digits. The check digit (position 2) is not checked because its
	// formula is not published.
	return checkDigits(s, 11)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0100101234", Length)
}
