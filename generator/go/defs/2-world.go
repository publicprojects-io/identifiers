// ==== canada-social-insurance-number
func validateCompact(s string) ErrorKind {
	// A SIN is exactly nine digits; anything else is Characters or Length.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
	// nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksLuhnDigit(t *testing.T) {
	expect(t, "046 454 286", none)
	expect(t, "046 454 287", Checksum)
}

// ==== australia-tax-file-number
func validateCompact(s string) ErrorKind {
	// Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// The ATO scheme has no separate check-digit formula: each digit is multiplied by its
	// position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
	// total must be a multiple of 11. Otherwise the number is reported as Checksum.
	if weightedSum(digitsOf(s), []int{1, 4, 3, 7, 5, 8, 6, 9, 10})%11 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksNineDigitWeights(t *testing.T) {
	expect(t, "123 456 782", none)
	expect(t, "123 456 78", Length)
	expect(t, "123 456 783", Checksum)
}

// ==== bharat-aadhaar
func validateCompact(s string) ErrorKind {
	// An Aadhaar number is always twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
	// issued, so it is reported as Structure.
	if s[0] == '0' || s[0] == '1' {
		return Structure
	}
	// The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
	// every swap of adjacent digits. A failure is reported as Checksum.
	if verhoeffValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestRejectsALeadingOneAndAWrongCheck(t *testing.T) {
	// A leading 1 is never issued, so the structure rule fires before the checksum is computed.
	expect(t, "1341 2341 2346", Structure)
	// The example number with its last digit changed fails the Verhoeff check.
	expect(t, "2341 2341 2345", Checksum)
}

// ==== chile-rol-unico-nacional
func validateCompact(s string) ErrorKind {
	// Character set: every character but the last is a digit (the RUT body), and the last is
	// the check character, a digit or the letter K standing for the value 10.
	shape := len(s) > 0
	if shape {
		for i := 0; i < len(s)-1; i++ {
			if s[i] < '0' || s[i] > '9' {
				shape = false
			}
		}
		last := s[len(s)-1]
		if !((last >= '0' && last <= '9') || last == 'K') {
			shape = false
		}
	}
	// Any other character (a lower-case k included) is reported as Characters.
	if !shape {
		return Characters
	}
	// The body has one to eight digits, so with the check character the length is 2 to 9.
	if len(s) < 2 || len(s) > 9 {
		return Length
	}
	// Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
	// 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
	body := digitsOf(s[:len(s)-1])
	sum := 0
	for i := 0; i < len(body); i++ {
		sum += body[len(body)-1-i] * (2 + i%6)
	}
	// The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
	// remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
	var expected byte
	switch n := 11 - sum%11; n {
	case 11:
		expected = '0'
	case 10:
		expected = 'K'
	default:
		expected = byte('0' + n)
	}
	// The computed character must equal the last character as given, else Checksum.
	if expected == s[len(s)-1] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksShortBodyAndKOrZeroCheck(t *testing.T) {
	expect(t, "1-9", none)
	expect(t, "100008-K", none)
	expect(t, "100002-0", none)
	expect(t, "100008-k", Characters)
	expect(t, "12.345.678-0", Checksum)
}

// ==== uruguay-cedula-de-identidad
func validateCompact(s string) ErrorKind {
	// Older cédulas have six body digits and newer ones seven; with the check digit that is
	// seven or eight digits in all.
	if e := checkDigits(s, 7, 8); e != none {
		return e
	}
	// The body is everything but the last (check) digit.
	body := digitsOf(s[:len(s)-1])
	// A six-digit body is left-padded with a zero so that it lines up with the seven weights.
	for len(body) < 7 {
		body = append([]int{0}, body...)
	}
	// The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
	// % 10 turns a result of 10 into 0.
	check := (10 - weightedSum(body, []int{2, 9, 8, 7, 6, 3, 4})%10) % 10
	// Compare with the last digit as given; a mismatch is Checksum.
	if check == int(number(s[len(s)-1:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksSixAndSevenDigitBodies(t *testing.T) {
	expect(t, "1.234.567-2", none)
	expect(t, "123.456-1", none)
	expect(t, "123.456-2", Checksum)
}

// ==== ecuador-cedula-de-identidad
func validateCompact(s string) ErrorKind {
	// A cédula is exactly ten digits.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	d := digitsOf(s)
	// Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
	// Ecuadorians registered abroad.
	province := field(s[0:2])
	// Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
	// the RUC numbering). A bad province or third digit is reported as Structure.
	if !((province >= 1 && province <= 24) || province == 30) || d[2] > 5 {
		return Structure
	}
	// Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
	// A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
	sum := 0
	for i := 0; i < 9; i++ {
		// Even positions (first, third, ...) are doubled; odd positions are kept.
		product := d[i]
		if i%2 == 0 {
			product *= 2
		}
		// Reduce a product of 10 to 18 to its digit sum.
		if product > 9 {
			product -= 9
		}
		sum += product
	}
	// The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
	if (10-sum%10)%10 == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksProvinceAbroadAndPersonDigit(t *testing.T) {
	expect(t, "1710034065", none)
	expect(t, "3010034068", none)
	expect(t, "2510034065", Structure)
	expect(t, "1760034065", Structure)
	expect(t, "1710034066", Checksum)
}

// ==== argentina-codigo-unico-de-identificacion-laboral
func validateCompact(s string) ErrorKind {
	// A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
	// yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
	switch s[:2] {
	case "20", "23", "24", "27", "30", "33", "34":
	default:
		return Structure
	}
	d := digitsOf(s)
	// Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
	// before the check digit). The check is 11 minus the remainder, with 11 written as 0.
	check := 11 - weightedSum(d, []int{5, 4, 3, 2, 7, 6, 5, 4, 3, 2})%11
	if check == 11 {
		check = 0
	}
	// A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
	// 10 here means no valid number exists. Otherwise digit 11 must equal the check.
	if check != 10 && check == d[10] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "2012345678", Length)
	expect(t, "00123456786", Structure)
	expect(t, "30123456786", Checksum)
}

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

// ==== south-africa-identity-number
func validateCompact(s string) ErrorKind {
	// A South African ID number is thirteen digits.
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
	// is not encoded, so 29 February is allowed in any year; an impossible day is Date.
	if !isMonthDay(field(s[2:4]), field(s[4:6])) {
		return Date
	}
	// Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
	// Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
	if s[10] != '0' && s[10] != '1' {
		return Structure
	}
	// Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
	// check over the whole number; failure is Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "8001015009287", Structure)
}

// ==== singapore-national-registration-identity-card
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Prefix letter, seven digits and check letter: nine characters.
	if len(s) != 9 {
		return Length
	}
	b := s
	// Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
	// F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
	// position 9 is a letter. Characters in the wrong places are Structure.
	if !(b[0] == 'S' || b[0] == 'T' || b[0] == 'F' || b[0] == 'G') || !isDigits(s[1:8]) || !(b[8] >= 'A' && b[8] <= 'Z') {
		return Structure
	}
	// The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
	// from the 1900s series (S and F) for the same seven digits.
	offset := 0
	if b[0] == 'T' || b[0] == 'G' {
		offset = 4
	}
	// The seven digits are weighted 2 7 6 5 4 3 2 from the left.
	sum := weightedSum(digitsOf(s[1:8]), []int{2, 7, 6, 5, 4, 3, 2}) + offset
	// The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
	// (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
	table := "XWUTRQPNMLK"
	if b[0] == 'S' || b[0] == 'T' {
		table = "JZIHGFEDCBA"
	}
	// The looked-up letter must equal the ninth character, else Checksum.
	if table[sum%11] == b[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "S1234567", Length)
	expect(t, "01234567D", Structure)
	expect(t, "F1234567D", Checksum)
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits occur; anything else is Characters.
	if !isUpperAlnum(s) {
		return Characters
	}
	// One letter and nine digits: ten characters.
	if len(s) != 10 {
		return Length
	}
	b := s
	// Position 1 is the letter of the city or county of first registration. Position 2 is the
	// sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
	// ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
	if !(b[0] >= 'A' && b[0] <= 'Z') || !(b[1] == '1' || b[1] == '2' || b[1] == '8' || b[1] == '9') || !isDigits(s[1:]) {
		return Structure
	}
	// The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
	// and sit out of alphabetical order, I=34 and O=35).
	letters := "ABCDEFGHJKLMNPQRSTUVXYWZIO"
	// The two-digit code for the first letter (its index in that order plus 10).
	position := 0
	for i := 0; i < len(letters); i++ {
		if letters[i] == b[0] {
			position = i
			break
		}
	}
	code := position + 10
	// The nine digits after the letter: sex digit, seven serial digits, check digit.
	d := digitsOf(s[1:])
	// Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
	// eight digits, and 1 to the check digit d[8].
	sum := code/10 + code%10*9 + weightedSum(d, []int{8, 7, 6, 5, 4, 3, 2, 1}) + d[8]
	// The total must be a multiple of 10, else Checksum.
	if sum%10 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0123456789", Structure)
	expect(t, "B123456789", Checksum)
}

// ==== nihon-kojin-bango
func validateCompact(s string) ErrorKind {
	// An Individual Number (My Number) is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// The first eleven digits, read from the right (the digit next to the check first), are
	// weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
	d := digitsOf(s[:11])
	weights := []int{2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6}
	sum := 0
	for i := 0; i < 11; i++ {
		sum += d[10-i] * weights[i]
	}
	remainder := sum % 11
	// Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
	check := 11 - remainder
	if remainder <= 1 {
		check = 0
	}
	// The twelfth digit must equal the computed check, else Checksum.
	if check == int(number(s[11:])) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksRemaindersZeroAndOne(t *testing.T) {
	expect(t, "1234 5678 9018", none)
	expect(t, "100000000080", none)
	expect(t, "100000000030", none)
	expect(t, "1234 5678 9019", Checksum)
}

// ==== zhongguo-jumin-shenfenzheng-haoma
func validateCompact(s string) ErrorKind {
	// Character set: all digits, except that the last character (the check) may be X, which
	// stands for the value 10. Lower-case x or any other character is Characters.
	shape := len(s) > 0
	if shape {
		for i := 0; i < len(s)-1; i++ {
			if s[i] < '0' || s[i] > '9' {
				shape = false
			}
		}
		last := s[len(s)-1]
		if !((last >= '0' && last <= '9') || last == 'X') {
			shape = false
		}
	}
	if !shape {
		return Characters
	}
	// Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
	if len(s) != 18 {
		return Length
	}
	// Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
	// full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
	// exactly; a date that does not exist is Date.
	if !isCalendarDate(field(s[6:10]), field(s[10:12]), field(s[12:14])) {
		return Date
	}
	// Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
	// MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
	weights := []int{7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}
	// The weighted sum modulo 11 selects the check character.
	index := weightedSum(digitsOf(s[:17]), weights) % 11
	// Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
	// down to 2. The selected character must equal the 18th, else Checksum.
	if "10X98765432"[index] == s[17] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// The number has no separators to strip, so the value is used exactly as given.
	return value
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "01010519491231002X", Checksum)
}

func TestChecksCheckXAndLeapYears(t *testing.T) {
	expect(t, "11010519491231002X", none)
	expect(t, "110105200002290021", none)
	expect(t, "11010519000229002X", Date)
	expect(t, "11010519491231002x", Characters)
	expect(t, "110105491231002", Length)
}

// ==== yisrael-teudat-zehut
func validateCompact(s string) ErrorKind {
	// The full nine-digit form, including leading zeros, is required.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
	total := 0
	for i, n := range digitsOf(s) {
		// Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
		product := n
		if i%2 == 1 {
			product *= 2
		}
		// A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
		if product > 9 {
			product -= 9
		}
		total += product
	}
	// The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
	if total%10 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksNineDigitsAndLuhn(t *testing.T) {
	expect(t, "000000018", none)
	expect(t, "18", Length)
	expect(t, "000000019", Checksum)
}

// ==== iran-kod-e-melli
func validateCompact(s string) ErrorKind {
	// A national code is ten digits (the first three identify the issuing office).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
	// common placeholder input, so ten identical digits are rejected as Structure.
	same := true
	for i := 0; i < len(s); i++ {
		if s[i] != s[0] {
			same = false
		}
	}
	if same {
		return Structure
	}
	d := digitsOf(s)
	// The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
	remainder := weightedSum(d, []int{10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11
	// A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
	check := 11 - remainder
	if remainder < 2 {
		check = remainder
	}
	// The tenth digit must equal the computed check, else Checksum.
	if check == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksRepeatedDigitsAndLowRemainders(t *testing.T) {
	expect(t, "0499370899", none)
	expect(t, "0499370090", none)
	expect(t, "0499370041", none)
	expect(t, "1111111111", Structure)
	expect(t, "0499370890", Checksum)
}

// ==== al-imarat-raqm-al-huwiyah
func validateCompact(s string) ErrorKind {
	// An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
	if e := checkDigits(s, 15); e != none {
		return e
	}
	// 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
	// it, so any other prefix is Structure.
	if s[:3] != "784" {
		return Structure
	}
	// The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "084198012345678", Structure)
	expect(t, "784098012345678", Checksum)
}

// ==== hong-kong-identity-card
func validateCompact(s string) ErrorKind {
	// Only upper-case letters and digits remain once separators and brackets are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The number of leading letters: one for most cards, two for some later series.
	letters := 0
	for letters < len(s) && s[letters] >= 'A' && s[letters] <= 'Z' {
		letters++
	}
	b := s
	// The layout: one or two letters, then six digits, then the check character (a digit or
	// A for the value 10), so the total length is the letter count plus seven.
	shape := letters >= 1 && letters <= 2 &&
		len(b) == letters+7 &&
		isDigits(s[letters:letters+6]) &&
		((b[len(b)-1] >= '0' && b[len(b)-1] <= '9') || b[len(b)-1] == 'A')
	// At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
	if !shape {
		if len(b) >= 8 && len(b) <= 9 {
			return Structure
		}
		return Length
	}
	// Letter values: A is 10 through Z at 35.
	letter := func(c byte) int { return int(c-'A') + 10 }
	// The checksum always uses two letter slots. With one letter the empty first slot counts
	// as a space, value 36; with two letters both are converted. b[letters - 1] is the last
	// letter.
	first := 36
	if letters != 1 {
		first = letter(b[0])
	}
	values := []int{first, letter(b[letters-1])}
	// Then the six digits, giving eight values in all.
	values = append(values, digitsOf(s[letters:letters+6])...)
	// The eight values are weighted 9 down to 2 from the left.
	sum := weightedSum(values, []int{9, 8, 7, 6, 5, 4, 3, 2})
	// The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
	// 1 to 9 are written as that digit.
	var expected byte
	switch n := 11 - sum%11; n {
	case 11:
		expected = '0'
	case 10:
		expected = 'A'
	default:
		expected = byte('0' + n)
	}
	// The computed character must equal the last character, else Checksum.
	if expected == b[len(b)-1] {
		return none
	}
	return Checksum
}

func compactUnchecked(value string) string {
	// Remove the usual separators, then the brackets printed around the check digit, so
	// "A123456(3)" becomes "A1234563".
	stripped := stripSeparators(value)
	out := make([]byte, 0, len(stripped))
	for i := 0; i < len(stripped); i++ {
		if stripped[i] != '(' && stripped[i] != ')' {
			out = append(out, stripped[i])
		}
	}
	return string(out)
}
// TESTS
func TestChecksOneAndTwoLetterPrefixes(t *testing.T) {
	expect(t, "A123456(3)", none)
	expect(t, "AB123402(A)", none)
	expect(t, "A123404(0)", none)
	expect(t, "ABC12345(6)", Structure)
	expect(t, "A123456(B)", Structure)
	expect(t, "A123456(4)", Checksum)
}

// ==== prathet-thai-lek-prajam-tua-prachachon
func validateCompact(s string) ErrorKind {
	// A Thai national ID number is thirteen digits (the first gives the person's category).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	d := digitsOf(s)
	// The first twelve digits are weighted 13 down to 2 from the left.
	sum := weightedSum(d, []int{13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2})
	// The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
	// It must equal the thirteenth digit, else Checksum.
	if (11-sum%11)%10 == d[12] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0101700203514", Checksum)
}

// ==== australia-individual-healthcare-identifier
func validateCompact(s string) ErrorKind {
	// An IHI is sixteen digits, in the same format as a card number.
	if e := checkDigits(s, 16); e != none {
		return e
	}
	// 80036 is the Australian healthcare issuer prefix and the following 0 marks an
	// individual (providers and organisations use 1 and 2); any other start is Structure.
	if s[:6] != "800360" {
		return Structure
	}
	// The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "800360876543210", Length)
	expect(t, "0003608765432109", Structure)
	expect(t, "8003600765432109", Checksum)
}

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

// ==== qazaqstan-zheke-saikestendiru-nomiri
func validateCompact(s string) ErrorKind {
	// An IIN is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	d := digitsOf(s)
	// Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
	if d[6] < 1 || d[6] > 6 {
		return Structure
	}
	// Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
	century := 1800 + (d[6]-1)/2*100
	// Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
	// date, leap years included, can be checked; an impossible date is Date.
	if !isCalendarDate(century+field(s[0:2]), field(s[2:4]), field(s[4:6])) {
		return Date
	}
	// First pass: the first eleven digits weighted 1 to 11, modulo 11.
	check := weightedSum(d, []int{1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}) % 11
	// A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
	// (3 to 11, then 1, 2).
	if check == 10 {
		check = weightedSum(d, []int{3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}) % 11
	}
	// If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
	// the check. Either failure is Checksum.
	if check != 10 && check == d[11] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "050101300016", Checksum)
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
func validateCompact(s string) ErrorKind {
	// The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
	// 31 December 1899 (the birth date), but that is not checked here.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Signed integers, because the first weight is negative (Go's int is already signed).
	d := digitsOf(s)
	// The first nine digits weighted -1 5 7 9 4 6 10 5 7 (only nine weights are given).
	sum := weightedSum(d, []int{-1, 5, 7, 9, 4, 6, 10, 5, 7})
	// The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
	// turns 10 into 0. The result must equal the tenth digit, else Checksum.
	if ((sum%11)+11)%11%10 == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "300632185", Length)
	expect(t, "0006321856", Checksum)
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
func validateCompact(s string) ErrorKind {
	// Both the national ID and the iqama are ten digits.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
	// leading digits are not issued, so they are Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// The tenth digit is a Luhn check over the whole number; failure is Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0000000008", Structure)
	expect(t, "2000000008", Checksum)
}

// ==== malaysia-kad-pengenalan
func validateCompact(s string) ErrorKind {
	// A MyKad number is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
	// February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
	// digit odd for men) are not checked. An impossible date is Date.
	if isMonthDay(field(s[2:4]), field(s[4:6])) {
		return none
	}
	return Date
}
// TESTS
func TestChecksMonthDayAndLeapDay(t *testing.T) {
	expect(t, "800101-14-5678", none)
	expect(t, "990229-14-5678", none)
	expect(t, "800230-14-5678", Date)
}

// ==== indonesia-nomor-induk-kependudukan
func validateCompact(s string) ErrorKind {
	// A NIK is sixteen digits.
	if e := checkDigits(s, 16); e != none {
		return e
	}
	// Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
	// No province is numbered 00, so that start is Structure.
	if s[:2] == "00" {
		return Structure
	}
	// Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
	day := field(s[6:8])
	if day > 40 {
		day -= 40
	}
	// Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
	// must be possible in some year, else Date.
	if isMonthDay(field(s[8:10]), day) {
		return none
	}
	return Date
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0071014501800001", Structure)
}
