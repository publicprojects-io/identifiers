// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
func validateCompact(s string) ErrorKind {
	// A personal identification number (PIN) is fourteen digits.
	if e := checkDigits(s, 14); e != none {
		return e
	}
	// The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
	// Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
	// digit is not checked because its algorithm is not published.
	if isCalendarDate(field(s[5:9]), field(s[3:5]), field(s[1:3])) {
		return none
	}
	return Date
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "2150119901001", Length)
	expect(t, "01501199010012", Structure)
	expect(t, "23002199010012", Date)
	expect(t, "12902200050011", none)
}
