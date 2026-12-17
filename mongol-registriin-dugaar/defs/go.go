// ==== mongol-registriin-dugaar
func validateCompact(s string) ErrorKind {
	// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
	const letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ"
	letter := func(c rune) bool {
		for _, l := range letters {
			if l == c {
				return true
			}
		}
		return false
	}
	digit := func(c rune) bool { return c >= '0' && c <= '9' }
	// Ranging over a string decodes code points (an invalid byte becomes U+FFFD, which is
	// neither a digit nor a letter).
	chars := []rune{}
	for _, c := range s {
		chars = append(chars, c)
	}
	// Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
	// fails too); anything else is Characters.
	if len(chars) == 0 {
		return Characters
	}
	for _, c := range chars {
		if !digit(c) && !letter(c) {
			return Characters
		}
	}
	// Two letters and eight digits: ten characters (not bytes), else Length.
	if len(chars) != 10 {
		return Length
	}
	// Characters 0-1 are letters and 2-9 digits; anything else is Structure.
	if !letter(chars[0]) || !letter(chars[1]) {
		return Structure
	}
	for _, c := range chars[2:] {
		if !digit(c) {
			return Structure
		}
	}
	// The eight digits, now ASCII, so byte positions are character positions.
	d := string(chars[2:])
	// A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
	month := field(d[2:4])
	year := 1900 + field(d[:2])
	if month > 20 {
		year = 2000 + field(d[:2])
		month -= 20
	}
	// The birth date must be a real day, else Date. The control digit is not checked.
	if isCalendarDate(year, month, field(d[4:6])) {
		return none
	}
	return Date
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "УБ9001011", Length)
	expect(t, "У190010112", Structure)
	expect(t, "УБ90130112", Date)
	expect(t, "ӨҮ02270934", none)
	expect(t, "уб90010112", Characters)
	expect(t, "UB90010112", Characters)
}
