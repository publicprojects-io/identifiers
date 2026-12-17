// ==== viet-nam-can-cuoc-cong-dan
func validateCompact(s string) ErrorKind {
	// Format only: twelve digits. No check digit is applied because none is published.
	return checkDigits(s, 12)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00108012345", Length)
}
