// ==== bharat-aadhaar
func validateCompact(s string) ErrorKind {
	// An Aadhaar number is always twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
	// issued, so it is reported as Structure.
	if s[0] == '0' || s[0] == '1' {
		return Structure
	}
	// The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
	// every swap of adjacent digits. A failure is reported as Checksum.
	if verhoeffValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestRejectsALeadingOneAndAWrongCheck(t *testing.T) {
	// A leading 1 is never issued, so the structure rule fires before the checksum is computed.
	expect(t, "1341 2341 2346", Structure)
	// The example number with its last digit changed fails the Verhoeff check.
	expect(t, "2341 2341 2345", Checksum)
}
