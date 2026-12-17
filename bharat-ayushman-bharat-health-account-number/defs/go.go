// ==== bharat-ayushman-bharat-health-account-number
func validateCompact(s string) ErrorKind {
	// Format only: fourteen digits. No check digit is applied because none is published.
	return checkDigits(s, 14)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567890123", Length)
}
