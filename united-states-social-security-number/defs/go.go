// ==== united-states-social-security-number
func validateCompact(s string) ErrorKind {
	// An SSN is nine digits.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Digits 1-3 are the area number.
	area := field(s[:3])
	// The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
	// (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
	// Structure; there is no checksum, so nothing else can be verified.
	if area == 0 || area == 666 || area >= 900 || s[3:5] == "00" || s[5:] == "0000" {
		return Structure
	}
	return none
}
// TESTS
func TestChecksExcludedAreaGroupAndSerial(t *testing.T) {
	expect(t, "123-45-6789", none)
	expect(t, "000-45-6789", Structure)
	expect(t, "666-45-6789", Structure)
	expect(t, "900-45-6789", Structure)
	expect(t, "123-00-6789", Structure)
	expect(t, "123-45-0000", Structure)
}
