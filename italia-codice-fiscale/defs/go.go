// ==== italia-codice-fiscale
func validateCompact(s string) ErrorKind {
	// Omocodia: when two people would get the same code, digits are replaced (from the right)
	// by these letters, L standing for 0, M for 1, ... V for 9.
	const omocodia = "LMNPQRSTUV"
	// Month letters: A January, B February, C March, D April, E May, H June, L July,
	// M August, P September, R October, S November, T December.
	const months = "ABCDEHLMPRST"
	// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
	// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
	// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
	// fixed by the decree that defines the code. Even positions use the plain value.
	odd := [26]int{
		1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
	}
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Always sixteen characters (else Length).
	if len(s) != 16 {
		return Length
	}
	// The index of byte c in a table, or -1 when it is not there.
	indexIn := func(table string, c byte) int {
		for i := 0; i < len(table); i++ {
			if table[i] == c {
				return i
			}
		}
		return -1
	}
	upper := func(c byte) bool { return c >= 'A' && c <= 'Z' }
	// A "numeric" position holds a digit or, after omocodia, its replacement letter.
	numeric := func(c byte) bool { return (c >= '0' && c <= '9') || indexIn(omocodia, c) >= 0 }
	// Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
	// 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
	// A letter where a number belongs, or vice versa, is a Structure error.
	shape := isUpper(s[:6]) &&
		numeric(s[6]) &&
		numeric(s[7]) &&
		upper(s[8]) &&
		numeric(s[9]) &&
		numeric(s[10]) &&
		upper(s[11]) &&
		numeric(s[12]) && numeric(s[13]) && numeric(s[14]) &&
		upper(s[15])
	if !shape {
		return Structure
	}
	// Read a numeric position back as its digit, undoing any omocodia replacement.
	digit := func(c byte) int {
		if i := indexIn(omocodia, c); i >= 0 {
			return i
		}
		return int(c - '0')
	}
	// Position 9 must be one of the twelve month letters; any other letter is Date.
	month := indexIn(months, s[8])
	if month < 0 {
		return Date
	}
	// Positions 10-11 are the day of birth.
	day := digit(s[9])*10 + digit(s[10])
	// Women have 40 added to the day (41-71); remove it to get the real day.
	if day > 40 {
		day -= 40
	}
	// The year in positions 7-8 has no century, so the month (index + 1) and day only need
	// to exist in some year, 29 February included (else Date).
	if !isMonthDay(month+1, day) {
		return Date
	}
	// Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
	// through the odd table and even positions (index 1, 3, ...) at their plain value. The
	// check is computed on the characters as written, omocodia letters included.
	sum := 0
	for i := 0; i < 15; i++ {
		c := s[i]
		// A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
		var value int
		if c >= '0' && c <= '9' {
			value = int(c - '0')
		} else {
			value = int(c - 'A')
		}
		if i%2 == 0 {
			sum += odd[value]
		} else {
			sum += value
		}
	}
	// The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
	if int(s[15]-'A') == sum%26 {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Only spaces are removed; letters are not re-cased, so lower case is reported later.
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		if value[i] != ' ' {
			out = append(out, value[i])
		}
	}
	return string(out)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "RSSMRA62B25E205I", none)
	expect(t, "RSSMRA62B25E205Y", Checksum)
}

func TestChecksFemaleDayAndOmocodia(t *testing.T) {
	expect(t, "RSSMRA85T50A562W", none)
	expect(t, "RSSMRA85T10A56NH", none)
	expect(t, "RSSMRA85G10A562S", Date)
	expect(t, "RSSMRA85B70A562S", Date)
	expect(t, "RSSMRA85T101562S", Structure)
}
