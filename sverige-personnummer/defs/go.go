// ==== sverige-personnummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), ten or twelve of them (else Length).
	if e := checkDigits(s, 10, 12); e != none {
		return e
	}
	// The twelve-digit form only adds the two century digits in front, so dropping them gives
	// the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
	ten := s
	if len(s) == 12 {
		ten = s[2:]
	}
	// In the ten-digit form, positions 3-4 are the month and 5-6 the day.
	mm := field(ten[2:4])
	dd := field(ten[4:6])
	// A samordningsnummer (coordination number, for people not registered as residents)
	// adds 60 to the day of birth; subtract it to recover the real day.
	if dd > 60 {
		dd -= 60
	}
	// With a four-digit year the full calendar date can be checked, leap years included.
	// With only YY the century is unknown, so just the month and day ranges are checked.
	var dateOK bool
	if len(s) == 12 {
		dateOK = isCalendarDate(field(s[0:4]), mm, dd)
	} else {
		dateOK = mm >= 1 && mm <= 12 && dd >= 1 && dd <= 31
	}
	// An impossible date is reported as Date.
	if !dateOK {
		return Date
	}
	// The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
	// ten digits; the century digits of the long form are not part of it.
	if luhnValid(ten) {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Remove the usual separators, and also "+", which in the printed form replaces "-" for
	// people aged 100 or more and so carries no information the digits need.
	stripped := stripSeparators(value)
	out := make([]byte, 0, len(stripped))
	for i := 0; i < len(stripped); i++ {
		if stripped[i] != '+' {
			out = append(out, stripped[i])
		}
	}
	return string(out)
}
// TESTS
func TestChecksPlusCoordinationAndLeapYears(t *testing.T) {
	expect(t, "811218+9876", none)
	expect(t, "811278-9873", none)
	expect(t, "20000229-2399", none)
	expect(t, "19000229-2399", Date)
	expect(t, "19811218-9877", Checksum)
}
