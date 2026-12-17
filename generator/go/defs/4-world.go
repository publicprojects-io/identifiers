// ==== al-jazair-al-raqm-al-tarifi-al-watani
func validateCompact(s string) ErrorKind {
	// Format only: eighteen digits. The control key is not checked because its algorithm is
	// not published.
	return checkDigits(s, 18)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "10900160123456001", Length)
}

// ==== al-kuwayt-al-raqm-al-madani
func validateCompact(s string) ErrorKind {
	// A Civil ID number is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	d := digitsOf(s)
	// The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
	// is a Structure error.
	if d[0] < 2 || d[0] > 3 {
		return Structure
	}
	// Map 2 to 1900 and 3 to 2000.
	century := 1700 + d[0]*100
	// Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
	check := 11 - weightedSum(d, []int{2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2})%11
	// A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
	// digit must equal it. Either failure is Checksum.
	if check < 10 && check == d[11] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "29001150123", Length)
	expect(t, "190011501239", Structure)
	expect(t, "290013501239", Date)
	expect(t, "290011501238", Checksum)
	expect(t, "290011501247", none)
	expect(t, "000000000027", Structure)
}

// ==== al-urdun-al-raqm-al-watani
func validateCompact(s string) ErrorKind {
	// Format only: ten digits. No check digit is applied because none is published.
	return checkDigits(s, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "957101234", Length)
}

// ==== angola-bilhete-de-identidade
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear once separators are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Nine digits, two characters and three digits make fourteen.
	if len(s) != 14 {
		return Length
	}
	// Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
	// calls them alphanumeric). A letter elsewhere is a Structure error.
	if isDigits(s[:9]) && isDigits(s[11:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "000000000LA00", Length)
	expect(t, "00000000ALA000", Structure)
	expect(t, "000000000LA00A", Structure)
	expect(t, "12345678901000", none)
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A FIN is exactly seven characters.
	if len(s) != 7 {
		return Length
	}
	// The letter O is never issued, to avoid confusion with the digit 0: Structure.
	for i := 0; i < len(s); i++ {
		if s[i] == 'O' {
			return Structure
		}
	}
	return none
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "5VBK5V", Length)
	expect(t, "5VBK5VO", Structure)
	expect(t, "5VBK5V0", none)
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
func validateCompact(s string) ErrorKind {
	// A VOEN is ten digits.
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
	// The ninth digit is not checked because its algorithm is not published.
	if s[9] == '1' || s[9] == '2' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "140005742", Length)
	expect(t, "1400057423", Structure)
	expect(t, "1525855852", none)
}

// ==== bharat-ayushman-bharat-health-account-number
func validateCompact(s string) ErrorKind {
	// Format only: fourteen digits. No check digit is applied because none is published.
	return checkDigits(s, 14)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567890123", Length)
}

// ==== bharat-permanent-account-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A PAN is exactly ten characters.
	if len(s) != 10 {
		return Length
	}
	// Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
	if !(isUpper(s[:5]) && isDigits(s[5:9]) && isUpper(s[9:])) {
		return Structure
	}
	// Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
	// Either failure is Structure. The check letter is not checked.
	switch s[3] {
	case 'A', 'B', 'C', 'F', 'G', 'H', 'J', 'L', 'P', 'T':
	default:
		return Structure
	}
	if field(s[5:9]) != 0 {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "ABCPE1234", Length)
	expect(t, "ABCPE12345", Structure)
	expect(t, "ABCXE1234F", Structure)
	expect(t, "ABCPE0000F", Structure)
	expect(t, "ABCCE1234F", none)
}

// ==== kenya-kra-personal-identification-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A KRA PIN is exactly eleven characters.
	if len(s) != 11 {
		return Length
	}
	// Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
	// letter; anything else is Structure.
	if (s[0] == 'A' || s[0] == 'P') && isDigits(s[1:10]) && s[10] >= 'A' && s[10] <= 'Z' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "A12345678Z", Length)
	expect(t, "B123456789Z", Structure)
	expect(t, "A1234567890", Structure)
	expect(t, "P051234567Q", none)
}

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

// ==== libya-al-raqm-al-watani
func validateCompact(s string) ErrorKind {
	// A national number is twelve digits.
	if e := checkDigits(s, 12); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
	// check digit is not checked because its algorithm is not published.
	if year := field(s[1:5]); year >= 1900 && year <= 2099 {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "11980001234", Length)
	expect(t, "319800012345", Structure)
	expect(t, "118800012345", Structure)
	expect(t, "220050012345", none)
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
func validateCompact(s string) ErrorKind {
	// A NUIT is nine digits.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	d := digitsOf(s)
	// The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
	remainder := weightedSum(d, []int{8, 9, 4, 5, 6, 7, 8, 9}) % 11
	// A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
	// digit must equal it, else Checksum.
	check := remainder
	if remainder == 10 {
		check = 1
	}
	if check == d[8] {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "12345678", Length)
	expect(t, "123456784", Checksum)
	expect(t, "401626638", none)
	expect(t, "100000131", none)
	expect(t, "100000130", Checksum)
}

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

// ==== pilipinas-philsys-card-number
func validateCompact(s string) ErrorKind {
	// Format only: sixteen digits. No check digit is applied because none is published.
	return checkDigits(s, 16)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789012", Length)
}

// ==== qatar-al-raqm-al-shakhsi
func validateCompact(s string) ErrorKind {
	// A QID is eleven digits.
	if e := checkDigits(s, 11); e != none {
		return e
	}
	// The first digit is the century of birth: 2 or 3; anything else is Structure.
	if s[0] == '2' || s[0] == '3' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "2856341234", Length)
	expect(t, "18563412345", Structure)
}

// ==== sakartvelo-piradi-nomeri
func validateCompact(s string) ErrorKind {
	// Format only: eleven digits. The check digit (position 2) is not checked because its
	// formula is not published.
	return checkDigits(s, 11)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0100101234", Length)
}

// ==== senegal-carte-d-identite-biometrique-cedeao
func validateCompact(s string) ErrorKind {
	// A card number is seventeen digits.
	if e := checkDigits(s, 17); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] != '1' && s[0] != '2' {
		return Structure
	}
	// Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
	if isCalendarDate(field(s[3:7]), field(s[7:9]), field(s[9:11])) {
		return none
	}
	return Date
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1011980011512345", Length)
	expect(t, "30119800115123456", Structure)
	expect(t, "10119800230123456", Date)
	expect(t, "21420000229000011", none)
}

// ==== senegal-numero-d-identification-national
func validateCompact(s string) ErrorKind {
	// Thirteen digits, or fourteen with the differentiation index.
	if e := checkDigits(s, 13, 14); e != none {
		return e
	}
	// The first digit is the sex: 1 male, 2 female; anything else is Structure.
	if s[0] == '1' || s[0] == '2' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123419850123", Length)
	expect(t, "3234198501234", Structure)
	expect(t, "22341985012341", none)
}

// ==== uganda-national-identification-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// A NIN is exactly fourteen characters.
	if len(s) != 14 {
		return Length
	}
	// Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
	// is Structure.
	if isUpper(s[:2]) && isDigits(s[2:10]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "CM90123456ABC", Length)
	expect(t, "C190123456ABCD", Structure)
	expect(t, "CM9012345AABCD", Structure)
	expect(t, "CF85012345678X", none)
}

// ==== zambia-national-registration-card-number
func validateCompact(s string) ErrorKind {
	// A National Registration Card number is nine digits once the slashes are removed.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// The last digit is the citizenship category, 1 to 3; anything else is Structure.
	if s[8] >= '1' && s[8] <= '3' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "12345678", Length)
	expect(t, "123456/78/4", Structure)
	expect(t, "479974/11/3", none)
}

// ==== zimbabwe-national-registration-number
func validateCompact(s string) ErrorKind {
	// The check letters in order of remainder, 0 to 22.
	const letters = "ZABCDEFGHJKLMNPQRSTVWXY"
	// Only digits and upper-case letters may appear once separators are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Two office digits, six or seven serial digits, one letter and two district digits.
	if len(s) < 11 || len(s) > 12 {
		return Length
	}
	n := len(s)
	letter := s[n-3]
	// Everything but the third-last character is digits and that character is a letter, else
	// Structure.
	if !(isDigits(s[:n-3]) && letter >= 'A' && letter <= 'Z' && isDigits(s[n-2:])) {
		return Structure
	}
	// The office code and serial as one number, modulo 23, indexes the letter table; a
	// different letter is Checksum.
	if letters[modulo(s[:n-3], 23)] == letter {
		return none
	}
	return Checksum
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "63123456B7", Length)
	expect(t, "63123456778", Structure)
	expect(t, "63-123456C78", Checksum)
	expect(t, "70-128273H70", none)
	expect(t, "70-1282730L70", none)
	expect(t, "08-123456S08", none)
}
