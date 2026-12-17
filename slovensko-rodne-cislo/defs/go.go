// ==== slovensko-rodne-cislo
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
	if e := checkDigits(s, 9, 10); e != none {
		return e
	}
	// Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
	yy := field(s[0:2])
	month := field(s[2:4])
	day := field(s[4:6])
	// The nine-digit form was only issued before 1954; a nine-digit number with a year of
	// 54 or above is not a shape that exists (Structure).
	if len(s) == 9 && yy >= 54 {
		return Structure
	}
	// Women have 50 added to the month; remove it.
	if month > 50 {
		month -= 50
	}
	// Since 2004, 20 more is added when all serial numbers for a birth date are used up;
	// remove that too (a woman's month can thus be 71-82).
	if month > 20 {
		month -= 20
	}
	// Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
	// the 2000s; everything else is from the 1900s.
	year := 1900 + yy
	if len(s) == 10 && yy < 54 {
		year = 2000 + yy
	}
	// The full date must exist in that year (else Date).
	if !isCalendarDate(year, month, day) {
		return Date
	}
	// The old nine-digit numbers have no check digit, so a valid date is all there is.
	if len(s) == 9 {
		return none
	}
	// Positions 1-9 and the check digit in position 10.
	first9 := number(s[:9])
	check := number(s[9:])
	// The check digit makes the whole ten-digit number divisible by 11. When the first nine
	// modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
	// a check of 0 instead. Neither case holding is a Checksum error.
	if number(s)%11 == 0 || (first9%11 == 10 && check == 0) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksNineDigitOverflowMonthAndMod11(t *testing.T) {
	expect(t, "530101/123", none)
	expect(t, "540101/123", Structure)
	expect(t, "047101/0012", none)
	expect(t, "800101/0040", none)
	expect(t, "010229/0016", Date)
	expect(t, "736028/5164", Checksum)
}
