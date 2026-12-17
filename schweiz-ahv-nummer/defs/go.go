// ==== schweiz-ahv-nummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
	// Switzerland; any other prefix is not an AHV number (Structure).
	if s[:3] != "756" {
		return Structure
	}
	// Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
	d := digitsOf(s)
	// EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
	// ... (even index weight 1, odd index weight 3) and added up.
	sum := 0
	for i := 0; i < 12; i++ {
		if i%2 == 0 {
			sum += d[i]
		} else {
			sum += d[i] * 3
		}
	}
	// The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
	// a mismatch with the thirteenth digit is Checksum.
	if (10-sum%10)%10 == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksCountryPrefixAndEan13(t *testing.T) {
	expect(t, "756.9217.0706.00", none)
	expect(t, "755.9217.0769.85", Structure)
	expect(t, "756.9217.0769.84", Checksum)
}
