// ==== nhs-number
func validateCompact(s string) ErrorKind {
	// Only digits are allowed (else Characters), and exactly ten of them (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
	d := digitsOf(s)
	// Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
	// and keep the remainder modulo 11; the tenth digit is not weighted.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	// The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
	check := 11 - remainder
	if remainder == 0 {
		check = 0
	}
	// A check of 10 cannot be written as one digit, so such numbers are never issued; any
	// other mismatch with the tenth digit is a typing error. Both report Checksum.
	if check == 10 || check != d[9] {
		return Checksum
	}
	// All rules passed.
	return none
}
// TESTS
func TestChecksModulus11AndUnissuedTen(t *testing.T) {
	expect(t, "9434765080", none)
	expect(t, "9434765030", Checksum)
	expect(t, "9434765918", Checksum)
}

// ==== alba-community-health-index
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten of them (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
	// century, so only a month/day pair that exists in some year (29 February included) is
	// required; anything else is reported as Date.
	if !isMonthDay(field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
	d := digitsOf(s)
	// Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	// 11 minus the remainder, with 11 written as 0.
	check := 11 - remainder
	if remainder == 0 {
		check = 0
	}
	// A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
	if check == 10 || check != d[9] {
		return Checksum
	}
	// Date and check digit are both valid.
	return none
}
// TESTS
func TestRejectsWrongCheckAndBadDate(t *testing.T) {
	// The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
	expect(t, "0101801239", Checksum)
	// Day 32 does not exist in any month, so the date rule fires before the checksum.
	expect(t, "3201801238", Date)
	// Nine digits is one short of the required ten.
	expect(t, "010101001", Length)
}

// ==== belgique-numero-de-registre-national
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
	month := field(s[2:4])
	day := field(s[4:6])
	// Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
	// people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
	// month, giving 20-32 or 40-52. Any other month value is a Date error.
	if month > 12 && !(month >= 20 && month <= 32) && !(month >= 40 && month <= 52) {
		return Date
	}
	// The day may be 00 (unknown) but never above 31. The month/day pair is not checked
	// against a calendar because of these placeholder values.
	if day > 31 {
		return Date
	}
	// Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
	// which is a Structure error rather than a date or checksum problem.
	if field(s[6:9]) == 0 {
		return Structure
	}
	// Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
	check := number(s[9:])
	base := number(s[:9])
	// The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
	expected := func(n uint64) uint64 { return 97 - n%97 }
	// For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
	// is the same as adding 2,000,000,000. The century is not written anywhere else, so the
	// number is valid if either form matches; neither matching is a Checksum error.
	if check == expected(base) || check == expected(2_000_000_000+base) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "20.01.01-001.37", none)
}

func TestChecksCenturyBisMonthsAndSerial(t *testing.T) {
	expect(t, "00.01.01-001.05", none)
	expect(t, "85.27.30-033.71", none)
	expect(t, "85.47.30-033.17", none)
	expect(t, "85.00.00-001.38", none)
	expect(t, "85.13.01-001.00", Date)
	expect(t, "85.07.30-000.61", Structure)
	expect(t, "85.07.30-033.29", Checksum)
}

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

// ==== polska-pesel
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
	d := digitsOf(s)
	// Positions 1-2 are the year within the century.
	yy := field(s[0:2])
	// Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
	monthField := field(s[2:4])
	// Positions 5-6 are the day.
	dd := field(s[4:6])
	// Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
	// 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
	// encode any century, so it is a Date error.
	var century int
	switch monthField / 20 {
	case 0:
		century = 1900
	case 1:
		century = 2000
	case 2:
		century = 2100
	case 3:
		century = 2200
	case 4:
		century = 1800
	default:
		return Date
	}
	// With the century known, the real month is the remainder and the full date must exist
	// (leap years included); otherwise Date.
	if !isCalendarDate(century+yy, monthField%20, dd) {
		return Date
	}
	// Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
	// weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
	check := (10 - weightedSum(d, []int{1, 3, 7, 9, 1, 3, 7, 9, 1, 3})%10) % 10
	// The eleventh digit must equal it; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksCenturyOffsetsAndLeapYears(t *testing.T) {
	expect(t, "99810100006", none)
	expect(t, "00222900009", none)
	expect(t, "00610100006", none)
	expect(t, "00422900009", Date)
	expect(t, "44051401358", Checksum)
}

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

// ==== france-numero-d-identification-au-repertoire
func validateCompact(s string) ErrorKind {
	// The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
	// including lower case, or an empty string, is a Characters error.
	if len(s) == 0 {
		return Characters
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= '0' && c <= '9') || c == 'A' || c == 'B') {
			return Characters
		}
	}
	// Thirteen-character body plus a two-digit key.
	if len(s) != 15 {
		return Length
	}
	// Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
	// 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
	// may hold a letter.
	department := s[5:7]
	// Everything before and after the department must be digits, and the department itself
	// either two digits or 2A / 2B; a letter anywhere else is a Structure error.
	if !isDigits(s[:5]) ||
		!(isDigits(department) || department == "2A" || department == "2B") ||
		!isDigits(s[7:]) {
		return Structure
	}
	// For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
	// whole island was department 20), turning the body into a plain 13-digit number.
	// Only the department can hold a letter at this point, so only it needs replacing.
	dep := department
	if dep == "2A" {
		dep = "19"
	} else if dep == "2B" {
		dep = "18"
	}
	body := s[:5] + dep + s[7:13]
	// The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
	// taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
	if 97-modulo(body, 97) == int(number(s[13:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "A55081416802538", Structure)
	expect(t, "055081416802538", Checksum)
}

// ==== turkiye-tc-kimlik-numarasi
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Numbers are never issued with a leading zero (Structure).
	if s[0] == '0' {
		return Structure
	}
	// Signed digit values, because the first check subtracts and can go negative.
	d := digitsOf(s)
	// Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
	odd := d[0] + d[2] + d[4] + d[6] + d[8]
	// Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
	even := d[1] + d[3] + d[5] + d[7]
	// First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
	// The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
	if ((odd*7-even)%10+10)%10 != d[9] {
		return Checksum
	}
	// Second check digit (position 11): the last digit of the sum of the first ten digits.
	total := 0
	for _, n := range d[:10] {
		total += n
	}
	if total%10 == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00000000146", Structure)
	expect(t, "20000000146", Checksum)
}

// ==== bulgaria-edinen-grazhdanski-nomer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
	d := digitsOf(s)
	// Positions 1-2 are the year within the century.
	yy := field(s[0:2])
	// Positions 3-4 are the month plus a century offset.
	monthField := field(s[2:4])
	// 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
	// offset gives the real month; out-of-range values are caught by the date check below.
	century, month := 1900, monthField
	if monthField > 40 {
		century, month = 2000, monthField-40
	} else if monthField > 20 {
		century, month = 1800, monthField-20
	}
	// Positions 5-6 are the day; the full date must exist in that year (else Date).
	if !isCalendarDate(century+yy, month, field(s[4:6])) {
		return Date
	}
	// Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
	// modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
	// written as 0 (the extra modulo 10 does exactly that).
	check := weightedSum(d, []int{2, 4, 8, 5, 10, 9, 7, 3, 6}) % 11 % 10
	// The tenth digit must match; otherwise Checksum.
	if check == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksCenturyMonthsAndRemainderTen(t *testing.T) {
	expect(t, "9921010012", none)
	expect(t, "0042290016", none)
	expect(t, "7501010010", none)
	expect(t, "0022290016", Date)
	expect(t, "7523169264", Checksum)
}

// ==== norge-fodselsnummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
	d := digitsOf(s)
	// Positions 1-2 are the day and 3-4 the month of birth.
	day := field(s[0:2])
	month := field(s[2:4])
	// A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
	// to the day; remove it to get the real day.
	if day > 40 {
		day -= 40
	}
	// An H-number (a temporary health-care number) adds 40 to the month in the same way.
	if month > 40 {
		month -= 40
	}
	// Positions 5-6 are the year within the century.
	yy := field(s[4:6])
	// Positions 7-9 are the individual number; its range, together with the year, fixes the
	// century of birth.
	serial := field(s[6:9])
	// Allocation rules:
	//   000-499 -> 1900-1999
	//   500-749 with year 54-99 -> 1854-1899
	//   900-999 with year 40-99 -> 1940-1999
	//   500-999 with year 00-39 -> 2000-2039
	// Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
	// birth year cannot be determined and the number is reported as Date.
	var century int
	switch {
	case serial < 500:
		century = 1900
	case serial < 750 && yy >= 54:
		century = 1800
	case serial >= 900 && yy >= 40:
		century = 1900
	case yy < 40:
		century = 2000
	default:
		return Date
	}
	// The resulting full date must exist, leap years included (else Date).
	if !isCalendarDate(century+yy, month, day) {
		return Date
	}
	// Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
	// written as 0. A result of 10 is kept as 10 so it can be rejected below.
	k := func(weights []int) int {
		n := 11 - weightedSum(d, weights)%11
		if n == 11 {
			return 0
		}
		return n
	}
	// The first check digit (position 10) covers the nine date and individual digits.
	k1 := k([]int{3, 7, 6, 1, 8, 9, 4, 5, 2})
	// The second check digit (position 11) covers those nine plus the first check digit.
	k2 := k([]int{5, 4, 3, 2, 7, 6, 5, 4, 3, 2})
	// Both must match their positions, and neither may be 10, because individual numbers
	// that would produce a two-digit check are skipped when numbers are issued (Checksum).
	if k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10 {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "81010750160", Date)
	expect(t, "11010750160", Checksum)
}

// ==== eesti-isikukood
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
	d := digitsOf(s)
	// The first digit is 1-8: odd for men, even for women, with each pair naming a century
	// (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
	if d[0] < 1 || d[0] > 8 {
		return Structure
	}
	// Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
	century := 1800 + (d[0]-1)/2*100
	// Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
	if balticCheck(d) == d[10] {
		return none
	}
	return Checksum
}

// balticCheck is the Estonian and Lithuanian check digit over the first ten digits of d: the
// weighted sum with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a
// single digit), a second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well,
// the check is 0.
func balticCheck(d []int) int {
	// First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
	check := weightedSum(d, []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11
	// A remainder of 10 cannot be written as one digit, so the weights are shifted by two
	// (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
	if check == 10 {
		check = weightedSum(d, []int{3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11
		// If the second pass also gives 10, the check digit is defined as 0.
		if check == 10 {
			check = 0
		}
	}
	// The resulting single digit, 0 to 9.
	return check
}
// TESTS
func TestChecksTwoPassModulus11AndCentury(t *testing.T) {
	expect(t, "50002290013", none)
	expect(t, "37605030064", none)
	expect(t, "30001010060", none)
	expect(t, "97605030299", Structure)
	expect(t, "10002290013", Date)
	expect(t, "37605030290", Checksum)
}

// ==== rodne-cislo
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

// ==== magyarorszag-taj-szam
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Digit values: d[0..8] the serial, d[8] the check digit.
	d := digitsOf(s)
	// Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
	// must equal the ninth digit, otherwise Checksum.
	if weightedSum(d, []int{3, 7, 3, 7, 3, 7, 3, 7})%10 == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksAlternatingThreeSevenWeights(t *testing.T) {
	expect(t, "111 111 110", none)
	expect(t, "123 456 788", none)
	expect(t, "111 111 111", Checksum)
}

// ==== rossiya-snils
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
	sum := weightedSum(digitsOf(s), []int{9, 8, 7, 6, 5, 4, 3, 2, 1})
	// The two-digit check: the sum itself when it fits in two digits; otherwise the sum
	// modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
	// or 101 both end up as 00 through this rule.
	var check int
	switch {
	case sum < 100:
		check = sum
	case sum%101 == 100:
		check = 0
	default:
		check = sum % 101
	}
	// Positions 10-11 read as a two-digit number must match; otherwise Checksum.
	if check == int(number(s[9:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksHundredAndHundredOneThresholds(t *testing.T) {
	expect(t, "112-233-445 95", none)
	expect(t, "22222207800", none)
	expect(t, "22222207900", none)
	expect(t, "99999999093", none)
	expect(t, "22222207801", Checksum)
}

// ==== suomi-henkilotunnus
func validateCompact(s string) ErrorKind {
	// Work on bytes so single positions can be matched directly.
	ascii := true
	for i := 0; i < len(s); i++ {
		if s[i] >= 0x80 {
			ascii = false
		}
	}
	// Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
	// sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
	// digits (individual number); position 11 a digit or upper-case check character.
	shape := ascii &&
		len(s) == 11 &&
		isDigits(s[0:6]) &&
		(s[6] == '+' || s[6] == '-' || (s[6] >= 'A' && s[6] <= 'F') || (s[6] >= 'U' && s[6] <= 'Y')) &&
		isDigits(s[7:10]) &&
		((s[10] >= '0' && s[10] <= '9') || (s[10] >= 'A' && s[10] <= 'Z'))
	// A string of the right length (in characters) has a wrong character somewhere, so it is
	// reported as Characters; any other length is Length.
	if !shape {
		n := 0
		for range s {
			n++
		}
		if n == 11 {
			return Characters
		}
		return Length
	}
	// The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
	century := 1900
	if s[6] == '+' {
		century = 1800
	} else if s[6] >= 'A' && s[6] <= 'F' {
		century = 2000
	}
	// Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[4:6]), field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
	// even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
	serial := field(s[7:10])
	if serial < 2 || serial > 899 {
		return Structure
	}
	// The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
	// sign left out.
	n := number(s[0:6] + s[7:10])
	// The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
	// are left out because they are easily confused with other characters.
	table := "0123456789ABCDEFHJKLMNPRSTUVWXY"
	// The remainder modulo 31 picks the character (it is always below 31).
	// Position 11 must be that character; otherwise Checksum.
	if table[n%31] == s[10] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Only spaces are removed: "-" and "+" are century signs and must stay in the value.
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		if value[i] != ' ' {
			out = append(out, value[i])
		}
	}
	return string(out)
}
// TESTS
func TestCoversProseExample(t *testing.T) {
	expect(t, "311280-888Y", none)
}

func TestChecksCenturySignsSerialAndLeapYear(t *testing.T) {
	expect(t, "131052+308T", none)
	expect(t, "131052U308T", none)
	expect(t, "290200A002C", none)
	expect(t, "290200+002C", Date)
	expect(t, "131052-001B", Structure)
	expect(t, "131052-900T", Structure)
	expect(t, "131052-308A", Checksum)
}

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

// ==== portugal-numero-de-identificacao-fiscal
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Digit values: d[0..8] the number, d[8] the check digit.
	d := digitsOf(s)
	// Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
	// remainder modulo 11, so 1 to 11.
	check := 11 - weightedSum(d, []int{9, 8, 7, 6, 5, 4, 3, 2})%11
	// 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
	// must match; otherwise Checksum.
	if check >= 10 {
		check = 0
	}
	if check == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksTenAndElevenMapToZero(t *testing.T) {
	expect(t, "123456789", none)
	expect(t, "200000080", none)
	expect(t, "200000020", none)
	expect(t, "123456780", Checksum)
}

// ==== latvija-personas-kods
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// New-style codes start with 32 and are otherwise random: no date and no check digit,
	// so nothing more can be verified.
	if s[:2] == "32" {
		return none
	}
	// Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
	d := digitsOf(s)
	// Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
	if d[6] > 2 {
		return Structure
	}
	// 0 is the 1800s, 1 the 1900s, 2 the 2000s.
	century := 1800 + d[6]*100
	// Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[4:6]), field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Weighted sum of the first ten digits (date, century digit and serial) with the fixed
	// weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
	sum := weightedSum(d, []int{1, 6, 3, 7, 9, 10, 5, 8, 4, 2})
	// The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
	// The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder is
	// just safe.
	check := ((1101-sum)%11 + 11) % 11 % 10
	// The eleventh digit must match; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksModernPrefixAndLegacyCentury(t *testing.T) {
	expect(t, "32009999999", none)
	expect(t, "290200-20017", none)
	expect(t, "290200-00017", Date)
	expect(t, "161175-39997", Structure)
	expect(t, "161175-19998", Checksum)
}

// ==== lietuva-asmens-kodas
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
	d := digitsOf(s)
	// The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
	if d[0] < 1 || d[0] > 6 {
		return Structure
	}
	// 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
	century := 1800 + (d[0]-1)/2*100
	// Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
	check := weightedSum(d, []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 1}) % 11
	// A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
	if check == 10 {
		check = weightedSum(d, []int{3, 4, 5, 6, 7, 8, 9, 1, 2, 3}) % 11
		// If that is 10 as well, the check digit is 0.
		if check == 10 {
			check = 0
		}
	}
	// The eleventh digit must match; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "03309240064", Structure)
	expect(t, "33319240064", Date)
	expect(t, "13309240064", Checksum)
}

// ==== hrvatska-osobni-identifikacijski-broj
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly eleven (else Length).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
	// date or other meaning, so the check is the only rule.
	d := digitsOf(s)
	// ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
	// 10 (with 0 replaced by 10), then double modulo 11.
	a := 10
	for _, n := range d[:10] {
		// Add the digit modulo 10.
		a = (a + n) % 10
		// Use 10 instead of 0, so the doubling below never collapses to 0.
		if a == 0 {
			a = 10
		}
		// Double modulo 11.
		a = a * 2 % 11
	}
	// The check digit is 11 minus the final value, with 10 written as 0.
	check := 11 - a
	if check == 10 {
		check = 0
	}
	// The eleventh digit must match; otherwise Checksum.
	if check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksIso7064Mod1110(t *testing.T) {
	expect(t, "69435151530", none)
	expect(t, "10000000000", none)
	expect(t, "69435151531", Checksum)
}

// ==== slovenija-emso
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
	d := digitsOf(s)
	// Positions 5-7 are the last three digits of the year of birth.
	yyy := field(s[4:7])
	// Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
	// is 1976).
	year := 1000 + yyy
	if yyy < 100 {
		year = 2000 + yyy
	}
	// Positions 3-4 month and 1-2 day; the full date must exist (else Date).
	if !isCalendarDate(year, field(s[2:4]), field(s[0:2])) {
		return Date
	}
	// Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
	// minus the remainder modulo 11, with 11 written as 0.
	check := 11 - weightedSum(d, []int{7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2})%11
	if check == 11 {
		check = 0
	}
	// A check of 10 cannot be written as one digit, so it is never issued; otherwise the
	// thirteenth digit must match. Both failures are Checksum.
	if check != 10 && check == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksMillenniumYearAndUnissuedTen(t *testing.T) {
	expect(t, "2902000500004", none)
	expect(t, "0101006500030", none)
	expect(t, "0101006500090", Checksum)
	expect(t, "2902900500004", Date)
}

// ==== romania-cod-numeric-personal
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly thirteen (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
	// d[12] check digit.
	d := digitsOf(s)
	// The first digit is 1-9; 0 is never used (Structure).
	if d[0] == 0 {
		return Structure
	}
	// Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
	// Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
	county := field(s[7:9])
	if !((county >= 1 && county <= 46) || county == 51 || county == 52) {
		return Structure
	}
	// Positions 4-5 are the month and 6-7 the day of birth.
	month := field(s[3:5])
	day := field(s[5:7])
	// The first digit gives the century for citizens: odd for men, even for women, with
	// 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
	// foreigners) the century is not encoded.
	century := 0
	switch d[0] {
	case 1, 2:
		century = 1900
	case 3, 4:
		century = 1800
	case 5, 6:
		century = 2000
	}
	// With a known century the full date (year from positions 2-3) must exist; without one
	// the month and day only need to exist in some year, 29 February included.
	var dateOK bool
	if century != 0 {
		dateOK = isCalendarDate(century+field(s[1:3]), month, day)
	} else {
		dateOK = isMonthDay(month, day)
	}
	// An impossible date is reported as Date.
	if !dateOK {
		return Date
	}
	// The check uses the fixed key 279146358279 as weights over the first twelve digits,
	// modulo 11.
	remainder := weightedSum(d, []int{2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}) % 11
	// A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
	// which must match position 13 (else Checksum).
	if remainder == 10 {
		remainder = 1
	}
	if remainder == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksCountiesForeignersAndRemainderTen(t *testing.T) {
	expect(t, "5000229510010", none)
	expect(t, "7990229010012", none)
	expect(t, "1800101010041", none)
	expect(t, "0800101221144", Structure)
	expect(t, "1800101471144", Structure)
	expect(t, "3000229010010", Date)
	expect(t, "1800101221145", Checksum)
}

// ==== osterreich-sozialversicherungsnummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
	d := digitsOf(s)
	// Serial numbers never start with 0 (Structure).
	if d[0] == 0 {
		return Structure
	}
	// Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
	// pair only needs to exist in some year, 29 February included (else Date).
	if !isMonthDay(field(s[6:8]), field(s[4:6])) {
		return Date
	}
	// Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
	// 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
	remainder := weightedSum(d, []int{3, 7, 9, 0, 5, 8, 4, 2, 1, 6}) % 11
	// A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
	// otherwise the fourth digit must match. Both failures are Checksum.
	if remainder != 10 && remainder == d[3] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0237010180", Structure)
}

// ==== island-kennitala
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
	d := digitsOf(s)
	// The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
	// value is not used (Structure).
	var century int
	switch d[9] {
	case 8:
		century = 1800
	case 9:
		century = 1900
	case 0:
		century = 2000
	default:
		return Structure
	}
	// Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
	day := field(s[0:2])
	// Remove the organisation offset to get the real day.
	if day > 40 {
		day -= 40
	}
	// Positions 5-6 year and 3-4 month; the full date must exist (else Date).
	if !isCalendarDate(century+field(s[4:6]), field(s[2:4]), day) {
		return Date
	}
	// Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
	// remainder modulo 11, with 11 written as 0.
	check := 11 - weightedSum(d, []int{3, 2, 7, 6, 5, 4, 3, 2})%11
	if check == 11 {
		check = 0
	}
	// A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
	if check != 10 && check == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksOrganisationDayCenturyAndTen(t *testing.T) {
	expect(t, "5201740019", none)
	expect(t, "2902000080", none)
	expect(t, "1201740709", Checksum)
	expect(t, "1201743391", Structure)
	expect(t, "2902000088", Date)
}

// ==== deutschland-krankenversichertennummer
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Always ten characters (else Length).
	if len(s) != 10 {
		return Length
	}
	// Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
	// A letter elsewhere or a digit in front is Structure.
	if !(s[0] >= 'A' && s[0] <= 'Z') || !isDigits(s[1:]) {
		return Structure
	}
	// The letter's place in the alphabet, 1 (A) to 26 (Z).
	position := int(s[0]-'A') + 1
	// Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
	digits := []int{position / 10, position % 10}
	// ... followed by the eight serial digits, giving the ten digits that are checked.
	digits = append(digits, digitsOf(s[1:9])...)
	// Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
	// doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
	sum := 0
	for i, n := range digits {
		product := n
		if i%2 == 1 {
			product = n * 2
		}
		sum += product/10 + product%10
	}
	// The last digit of the sum is the check digit in position 10 (else Checksum).
	if sum%10 == int(s[9]-'0') {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0123456780", Structure)
}

// ==== polska-numer-identyfikacji-podatkowej
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
	d := digitsOf(s)
	// The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
	remainder := weightedSum(d, []int{6, 5, 7, 2, 3, 4, 5, 6, 7}) % 11
	// The remainder is the check digit; 10 cannot be one digit, so such numbers are never
	// issued. A mismatch or a 10 is Checksum.
	if remainder != 10 && remainder == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0234563218", Checksum)
}

// ==== united-kingdom-national-insurance-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Two prefix letters, six digits and one suffix letter: nine characters (else Length).
	if len(s) != 9 {
		return Length
	}
	// A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
	// never used because they are easily misread.
	firstOK := func(c byte) bool {
		return c >= 'A' && c <= 'Z' && c != 'D' && c != 'F' && c != 'I' && c != 'Q' && c != 'U' && c != 'V'
	}
	// Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
	// digits. Position 9: the suffix A, B, C or D.
	shape := firstOK(s[0]) &&
		firstOK(s[1]) &&
		s[1] != 'O' &&
		isDigits(s[2:8]) &&
		s[8] >= 'A' && s[8] <= 'D'
	// Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
	// (the last is used for temporary numbers). A bad shape or one of these is Structure.
	if !shape {
		return Structure
	}
	switch s[:2] {
	case "BG", "GB", "KN", "NK", "NT", "TN", "ZZ":
		return Structure
	}
	// There is no check digit, so the shape is all that can be verified.
	return none
}
// TESTS
func TestCoversProseExample(t *testing.T) {
	expect(t, "AB123456A", none)
}

// ==== danmark-personnummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Positions 5-6 are the year within the century.
	yy := field(s[4:6])
	// Position 7, the first of the four serial digits, encodes the century.
	d7 := field(s[6:7])
	// CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
	// 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
	var century int
	switch {
	case d7 <= 3:
		century = 1900
	case d7 == 4 || d7 == 9:
		if yy <= 36 {
			century = 2000
		} else {
			century = 1900
		}
	default:
		if yy <= 57 {
			century = 2000
		} else {
			century = 1800
		}
	}
	// Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
	// (odd for men, even for women) is not a check digit for numbers issued since 2007, so
	// no checksum is enforced.
	if isCalendarDate(century+yy, field(s[2:4]), field(s[0:2])) {
		return none
	}
	return Date
}
// TESTS
func TestChecksSeventhDigitCenturyMatrix(t *testing.T) {
	expect(t, "290200-4000", none)
	expect(t, "290200-0000", Date)
	expect(t, "290258-5000", Date)
	expect(t, "290240-9000", none)
}

// ==== espana-codigo-de-identificacion-fiscal
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (else Characters).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Eight digits plus one letter: nine characters (else Length).
	if len(s) != 9 {
		return Length
	}
	// Positions 1-8 must be digits and position 9 a letter (else Structure).
	if !isDigits(s[:8]) || !(s[8] >= 'A' && s[8] <= 'Z') {
		return Structure
	}
	// The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
	// I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
	table := "TRWAGMYFPDXBNJZSQVHLCKE"
	// The eight-digit number modulo 23 picks the letter (always below 23).
	// Position 9 must be that letter; otherwise Checksum.
	if table[number(s[:8])%23] == s[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "99111222J", none)
	expect(t, "99111222M", Checksum)
}

// ==== nederland-burgerservice-nummer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly nine (else Length).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// Signed digit values, because the last digit has a negative weight.
	d := digitsOf(s)
	// The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
	// ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
	sum := weightedSum(d, []int{9, 8, 7, 6, 5, 4, 3, 2, -1})
	// The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
	// issued. Either failure is Checksum.
	if sum%11 == 0 && sum != 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksElfproefAndRejectsAllZeros(t *testing.T) {
	expect(t, "111222333", none)
	expect(t, "000000000", Checksum)
	expect(t, "111222334", Checksum)
}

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
