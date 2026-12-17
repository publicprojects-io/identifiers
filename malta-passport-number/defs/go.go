// ==== malta-passport-number
func validateCompact(s string) ErrorKind {
	// Format only: seven digits. No check digit is applied because none is published.
	return checkDigits(s, 7)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456", Length)
}
