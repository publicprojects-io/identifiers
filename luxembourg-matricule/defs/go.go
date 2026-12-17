// ==== luxembourg-matricule
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
	// date must exist (else Date).
	if !isCalendarDate(field(s[0:4]), field(s[4:6]), field(s[6:8])) {
		return Date
	}
	// Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
	// together must pass the Luhn test.
	luhn := luhnValid(s[:12])
	// Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
	// digit), so it is tested on those eleven followed by the last digit.
	verhoeff := verhoeffValid(s[:11] + s[12:])
	// Both check digits must hold; either failing is Checksum.
	if luhn && verhoeff {
		return none
	}
	return Checksum
}
// TESTS
func TestRejectsEachCheckDigit(t *testing.T) {
	// The example with its Luhn digit (position 12) changed from 3 to 4.
	expect(t, "1893120105742", Checksum)
	// The example with its Verhoeff digit (position 13) changed from 2 to 3.
	expect(t, "1893120105733", Checksum)
	// Month 13 does not exist, so the date rule fires before either check digit.
	expect(t, "1893130105732", Date)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "189312010573", Length)
}
