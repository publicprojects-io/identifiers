// ==== mexico-clave-unica-de-registro-de-poblacion
func validateCompact(s string) ErrorKind {
	// Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
	// else (lower case, spaces, punctuation) is Characters.
	if len(s) == 0 {
		return Characters
	}
	for _, c := range s {
		if !((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || c == 'Ñ') {
			return Characters
		}
	}
	// Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
	count := 0
	for range s {
		count++
	}
	if count != 18 {
		return Length
	}
	// RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
	// real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
	if len(s) != 18 {
		return Structure
	}
	b := s
	// Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
	// 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
	// consonants of the names (five letters together), 17 a digit or letter that tells apart
	// people with the same data (and marks the century), 18 the check digit.
	shape := isUpper(s[0:4]) &&
		isDigits(s[4:10]) &&
		(b[10] == 'H' || b[10] == 'M' || b[10] == 'X') &&
		isUpper(s[11:16]) &&
		isUpperAlnum(s[16:17]) &&
		b[17] >= '0' && b[17] <= '9'
	// A character of the right kind in the wrong place is Structure.
	if !shape {
		return Structure
	}
	// Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
	// here, so 29 February is accepted for any year; an impossible day is Date.
	if !isMonthDay(field(s[6:8]), field(s[8:10])) {
		return Date
	}
	// Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
	// 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
	value := func(c byte) int {
		switch {
		case c >= '0' && c <= '9':
			return int(c - '0')
		case c >= 'A' && c <= 'N':
			return int(c-'A') + 10
		default:
			return int(c-'A') + 11
		}
	}
	// The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
	sum := 0
	for i := 0; i < 17; i++ {
		sum += value(b[i]) * (18 - i)
	}
	// The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
	if (10-sum%10)%10 == int(b[17]-'0') {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// A CURP has no separators to strip, so the value is used exactly as given.
	return value
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "GODE561231HDFRRN0", Length)
	expect(t, "0ODE561231HDFRRN00", Structure)
	expect(t, "GODE560231HDFRRN00", Date)
	expect(t, "AODE561231HDFRRN00", Checksum)
}

func TestChecksSexLetterAndEnye(t *testing.T) {
	expect(t, "GODE560229XDFRRN04", none)
	expect(t, "GODE561231\u00d1DFRRN00", Structure)
	expect(t, "GODE561231ZDFRRN00", Structure)
}
