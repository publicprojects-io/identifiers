// ==== aotearoa-national-health-index
func validateCompact(s string) ErrorKind {
	// The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
	// A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
	const letters = "ABCDEFGHJKLMNPQRSTUVWXYZ"
	// Anything other than digits and upper-case letters is a Characters error.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Both formats are exactly seven characters long; anything else is a Length error.
	if len(s) != 7 {
		return Length
	}
	// Position of the byte in the NHI alphabet, or -1 when it is not one of the 24 letters
	// (so I and O are rejected).
	position := func(c byte) int {
		for i := 0; i < len(letters); i++ {
			if letters[i] == c {
				return i
			}
		}
		return -1
	}
	// True when the byte is one of the 24 NHI letters.
	letter := func(c byte) bool { return position(c) >= 0 }
	// Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
	// character class here, or an I or O, is a Structure error.
	if !(letter(s[0]) && letter(s[1]) && letter(s[2]) && isDigits(s[3:5])) {
		return Structure
	}
	// New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
	// is unconfirmed, so the shape alone is accepted and no check is applied.
	if letter(s[5]) && letter(s[6]) {
		return none
	}
	// Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
	// digit) are digits. A mix such as one letter and one digit fits neither format.
	if !isDigits(s[5:7]) {
		return Structure
	}
	// Value of one character: a letter is its 1-based position in the alphabet, a digit its
	// face value.
	value := func(c byte) int {
		if i := position(c); i >= 0 {
			return i + 1
		}
		return int(c) - '0'
	}
	// Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
	values := make([]int, 6)
	for i := 0; i < 6; i++ {
		values[i] = value(s[i])
	}
	remainder := weightedSum(values, []int{7, 6, 5, 4, 3, 2}) % 11
	// A remainder of 0 would need a check of 11, which cannot be written; such numbers are
	// never issued, so this is reported as a Checksum error.
	if remainder == 0 {
		return Checksum
	}
	// The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
	// must equal the last digit, else a Checksum error.
	if (11-remainder)%10 == int(s[6])-'0' {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksTheOriginalFormat(t *testing.T) {
	// A valid original-format number whose check digit matches.
	expect(t, "ZZZ0024", none)
	// Another valid number with ordinary letters, from the published test range.
	expect(t, "ABC1235", none)
	// The same payload as a valid number with a wrong final digit fails the check.
	expect(t, "ZZZ0017", Checksum)
	// The letter I is not in the NHI alphabet, so the shape is wrong.
	expect(t, "ZZI0016", Structure)
	// Lower-case letters are not accepted.
	expect(t, "zzz0016", Characters)
}
func TestAcceptsTheNewFormatShape(t *testing.T) {
	// AAANNAX: the new format is accepted on shape alone.
	expect(t, "ABC12DV", none)
	// A letter then a digit at the end fits neither format.
	expect(t, "ABC12D1", Structure)
	// The letter O is excluded from the alphabet in the new format too.
	expect(t, "ABC12OV", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "ZZZ001", Length)
}

// ==== brasil-cartao-nacional-de-saude
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters) and exactly fifteen of them (else Length).
	if e := checkDigits(s, 15); e != none {
		return e
	}
	// The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
	// provisional one. Any other leading digit is not issued, so it is a Structure error.
	switch s[0] {
	case '1', '2', '7', '8', '9':
	default:
		return Structure
	}
	// Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
	weights := make([]int, 15)
	for i := range weights {
		weights[i] = 15 - i
	}
	// A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
	if weightedSum(digitsOf(s), weights)%11 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksTheWeightedSum(t *testing.T) {
	// Changing the last digit of a valid number breaks the multiple-of-11 sum.
	expect(t, "700000000000006", Checksum)
	// A leading 3 is not a card type that is issued.
	expect(t, "300000000000005", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "70000000000000", Length)
}

// ==== cesko-cestovni-pas
func validateCompact(s string) ErrorKind {
	// Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
	// applied because none is published.
	return checkDigits(s, 8, 9)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567", Length)
}

// ==== kypros-national-passport-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear; anything else is a Characters error.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The series letter fixes the expected length: E (pre-2010) is 7 characters, K
	// (biometric) is 9. Any other first character is not a known series: Structure.
	var ok bool
	switch s[0] {
	case 'E':
		ok = len(s) == 7
	case 'K':
		ok = len(s) == 9
	default:
		return Structure
	}
	// A known series letter with the other series' length (or any other length) is Length.
	if !ok {
		return Length
	}
	// Everything after the series letter must be digits. No check digit is applied because
	// none is published.
	if isDigits(s[1:]) {
		return none
	}
	return Structure
}
// TESTS
func TestAcceptsBothGenerations(t *testing.T) {
	// An older E-series passport number of seven characters.
	expect(t, "E123456", none)
	// An E-series number with the K-series length is rejected on length.
	expect(t, "E12345678", Length)
	// X is not a passport series letter.
	expect(t, "X1234567", Structure)
}

// ==== ellada-dematerialised-securities-system
func validateCompact(s string) ErrorKind {
	// Format only: ten digits. No check digit is applied because none is published.
	return checkDigits(s, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789", Length)
}

// ==== espana-tarjeta-sanitaria-individual
func validateCompact(s string) ErrorKind {
	// Regional layouts differ, so only the character set is common: digits and upper-case
	// letters, else a Characters error.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
	// digit is applied because no common one is published.
	if len(s) >= 8 && len(s) <= 16 {
		return none
	}
	return Length
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00000000000000000000", Length)
}

// ==== eire-individual-health-identifier
func validateCompact(s string) ErrorKind {
	// Format only: ten digits. No check digit is applied because the HSE publishes none.
	return checkDigits(s, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789", Length)
}

// ==== liechtenstein-national-identity-card-number
func validateCompact(s string) ErrorKind {
	// Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
	// The error reported is the one from the 2+9 attempt. No check digit is published.
	if lettersThenDigits(s, 2, 8) == none {
		return none
	}
	return lettersThenDigits(s, 2, 9)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "ID0221435860", Length)
	expect(t, "0D022143586", Structure)
}

// ==== liechtenstein-passport-number
func validateCompact(s string) ErrorKind {
	// Format only: one letter then five digits. No check digit is applied because none is
	// published.
	return lettersThenDigits(s, 1, 5)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "R0053", Length)
	expect(t, "000536", Structure)
}

// ==== portugal-passaporte
func validateCompact(s string) ErrorKind {
	// Format only: one letter then six digits. No check digit is applied because none is
	// published.
	return lettersThenDigits(s, 1, 6)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "C12345", Length)
	expect(t, "0123456", Structure)
}

// ==== romania-pasaport
func validateCompact(s string) ErrorKind {
	// Format only: two letters then six digits. No check digit is applied because none is
	// published.
	return lettersThenDigits(s, 2, 6)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "AB12345", Length)
	expect(t, "0B123456", Structure)
}

// ==== slovensko-pas
func validateCompact(s string) ErrorKind {
	// Format only: two letters then seven digits. No check digit is applied because none is
	// published.
	return lettersThenDigits(s, 2, 7)
}

// lettersThenDigits checks that s is exactly `letters` upper-case letters followed by `digits`
// digits: a non-alphanumeric or lower-case character is Characters, the wrong total length is
// Length, and letters and digits in the wrong places are Structure.
func lettersThenDigits(s string, letters, digits int) ErrorKind {
	// Reject anything outside digits and upper-case letters first.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The total length is fixed by the layout.
	if len(s) != letters+digits {
		return Length
	}
	// The prefix must be all letters and the rest all digits.
	if isUpper(s[:letters]) && isDigits(s[letters:]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "AB123456", Length)
	expect(t, "0B1234567", Structure)
}

// ==== lietuva-pasas
func validateCompact(s string) ErrorKind {
	// Format only: eight digits. No check digit is applied because none is published.
	return checkDigits(s, 8)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567", Length)
}

// ==== malta-national-identification-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear; anything else is a Characters error.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Seven digits plus one suffix letter make eight characters.
	if len(s) != 8 {
		return Length
	}
	// Positions 0-6 must be digits and position 7 one of the eight registration suffix
	// letters; any other letter there is a Structure error. No check digit is applied because
	// none is published.
	suffix := false
	switch s[7] {
	case 'A', 'B', 'G', 'H', 'L', 'M', 'P', 'Z':
		suffix = true
	}
	if isDigits(s[:7]) && suffix {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0123456", Length)
	expect(t, "A123456M", Structure)
}

// ==== malta-passport-number
func validateCompact(s string) ErrorKind {
	// Format only: seven digits. No check digit is applied because none is published.
	return checkDigits(s, 7)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456", Length)
}

// ==== nederland-paspoort-nummer
func validateCompact(s string) ErrorKind {
	// Dutch passports and identity cards share one document-number layout.
	return dutchDocumentNumber(s)
}

// dutchDocumentNumber checks the Dutch travel-document number layout: nine digits or
// upper-case letters (else Characters or Length), two letters first, a digit last, and no
// letter O anywhere (else Structure). No check digit is published, so none is applied.
func dutchDocumentNumber(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The document number is always nine characters.
	if len(s) != 9 {
		return Length
	}
	// Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
	// letter O is never issued so it cannot be confused with the digit 0.
	hasO := false
	for i := 0; i < len(s); i++ {
		if s[i] == 'O' {
			hasO = true
		}
	}
	shape := isUpper(s[:2]) && s[8] >= '0' && s[8] <= '9' && !hasO
	// Any deviation from that layout is a Structure error.
	if shape {
		return none
	}
	return Structure
}
// TESTS
func TestRejectsTheLetterO(t *testing.T) {
	// The letter O is never used in a document number.
	expect(t, "SPOCI2014", Structure)
	// The second character must be a letter, not a digit.
	expect(t, "S1ECI2014", Structure)
	// The last character must be a digit.
	expect(t, "SPECI201X", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "SPECI201", Length)
}

// ==== nederland-identiteitskaart-nummer
func validateCompact(s string) ErrorKind {
	// Identity cards use the same document-number layout as Dutch passports.
	return dutchDocumentNumber(s)
}

// dutchDocumentNumber checks the Dutch travel-document number layout: nine digits or
// upper-case letters (else Characters or Length), two letters first, a digit last, and no
// letter O anywhere (else Structure). No check digit is published, so none is applied.
func dutchDocumentNumber(s string) ErrorKind {
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// The document number is always nine characters.
	if len(s) != 9 {
		return Length
	}
	// Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
	// letter O is never issued so it cannot be confused with the digit 0.
	hasO := false
	for i := 0; i < len(s); i++ {
		if s[i] == 'O' {
			hasO = true
		}
	}
	shape := isUpper(s[:2]) && s[8] >= '0' && s[8] <= '9' && !hasO
	// Any deviation from that layout is a Structure error.
	if shape {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "IZR12345", Length)
	expect(t, "0ZR123456", Structure)
}

// ==== pilipinas-philhealth-identification-number
func validateCompact(s string) ErrorKind {
	// Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
	return checkDigits(s, 12)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "12345678901", Length)
}

// ==== hanguk-jumin-deungnok-beonho
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
	// 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
	century := 2000
	switch s[6] {
	case '9', '0':
		century = 1800
	case '1', '2', '5', '6':
		century = 1900
	}
	// Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
	// must exist, else a Date error. The legacy check digit is not applied because numbers
	// issued since October 2020 no longer satisfy it.
	if isCalendarDate(century+field(s[0:2]), field(s[2:4]), field(s[4:6])) {
		return none
	}
	return Date
}
// TESTS
func TestUsesTheCenturyDigit(t *testing.T) {
	// Century digit 3 means 2000, a leap year, so 29 February exists.
	expect(t, "000229-3000000", none)
	// Century digit 1 means 1900, not a leap year, so 29 February does not exist.
	expect(t, "000229-1000000", Date)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "800101123456", Length)
}

// ==== misr-al-raqm-al-qawmi
func validateCompact(s string) ErrorKind {
	// Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
	// Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
	// governorates, and 88 for people born abroad.
	governorates := [28]int{
		1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
		33, 34, 35, 88,
	}
	// Digits only (else Characters), fourteen of them (else Length).
	if e := checkDigits(s, 14); e != none {
		return e
	}
	// Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
	// not issued, so they are a Structure error.
	var century int
	switch s[0] {
	case '2':
		century = 1900
	case '3':
		century = 2000
	default:
		return Structure
	}
	// Positions 1-6 are YYMMDD; combined with the century they must be a real date.
	if !isCalendarDate(century+field(s[1:3]), field(s[3:5]), field(s[5:7])) {
		return Date
	}
	// Positions 7-8 are the governorate of birth, which must be in the table. The serial
	// (9-12) is free and the final digit is not checked because its algorithm is unpublished.
	code := field(s[7:9])
	for _, g := range governorates {
		if g == code {
			return none
		}
	}
	return Structure
}
// TESTS
func TestChecksCenturyDateAndGovernorate(t *testing.T) {
	// Century digit 1 is not issued.
	expect(t, "19001011234567", Structure)
	// 30 February 1990 is not a real date.
	expect(t, "29002301234567", Date)
	// Governorate 99 does not exist.
	expect(t, "29001019934567", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "2900101123456", Length)
}

// ==== viet-nam-can-cuoc-cong-dan
func validateCompact(s string) ErrorKind {
	// Format only: twelve digits. No check digit is applied because none is published.
	return checkDigits(s, 12)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00108012345", Length)
}

// ==== pakistan-computerized-national-identity-card
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
	// they are a Structure error. There is no check digit to apply.
	if s[0] >= '1' && s[0] <= '7' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "352021234567", Length)
	expect(t, "0520212345671", Structure)
}

// ==== colombia-cedula-de-ciudadania
func validateCompact(s string) ErrorKind {
	// Format only: 6 to 10 digits once the dots are removed. There is no check digit.
	return checkDigits(s, 6, 7, 8, 9, 10)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "10203040500", Length)
}

// ==== nigeria-national-identification-number
func validateCompact(s string) ErrorKind {
	// Format only: eleven digits. No check digit is applied because none is published.
	return checkDigits(s, 11)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1234567890", Length)
}

// ==== peru-documento-nacional-de-identidad
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (the check character can be a letter).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Eight digits alone, or eight digits plus the check character.
	if len(s) != 8 && len(s) != 9 {
		return Length
	}
	// The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
	// Characters because the number part allows only digits.
	if !isDigits(s[:8]) {
		return Characters
	}
	// Without the optional check character there is nothing more to verify.
	if len(s) == 8 {
		return none
	}
	// r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
	// the two equivalent check tables below.
	r := weightedSum(digitsOf(s[:8]), []int{3, 2, 7, 6, 5, 4, 3, 2}) % 11
	check := s[8]
	// The check may be printed as a digit (table 65432110987) or as a letter (table
	// KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
	if "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check {
		return none
	}
	return Checksum
}
// TESTS
func TestAcceptsWithOrWithoutTheCheckCharacter(t *testing.T) {
	// The bare eight-digit number has no check to fail.
	expect(t, "10117410", none)
	// The letter form of the check character is accepted (G pairs with digit 2).
	expect(t, "10117410-G", none)
	// A wrong check digit is rejected.
	expect(t, "10117410-3", Checksum)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "1011741020", Length)
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
func validateCompact(s string) ErrorKind {
	// Format only: eleven digits. The Luhn check is not enforced here because some valid early
	// cédulas fail it; LuhnCheckPasses exposes it as an advisory check instead.
	return checkDigits(s, 11)
}

// LuhnCheckPasses reports whether the cédula, separators ignored, passes the Luhn check. A
// failure is a warning, not a rejection: a few early numbers fail it and are still valid.
//
//	LuhnCheckPasses("001-1391820-5") // true
func LuhnCheckPasses(value string) bool {
	// Strip the dashes, then run the standard Luhn check over all eleven digits.
	return luhnValid(compactUnchecked(value))
}
// TESTS
func TestLuhnIsAdvisory(t *testing.T) {
	// A number failing Luhn is still accepted by validate.
	expect(t, "001-1391820-4", none)
	// The advisory check reports the Luhn failure.
	if LuhnCheckPasses("001-1391820-4") {
		t.Errorf("LuhnCheckPasses accepted 001-1391820-4")
	}
	// The documented example passes.
	if !LuhnCheckPasses("001-1391820-5") {
		t.Errorf("LuhnCheckPasses rejected 001-1391820-5")
	}
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0011391820", Length)
}

// ==== costa-rica-cedula-de-identidad
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
	// (else Length).
	if e := checkDigits(s, 9, 10); e != none {
		return e
	}
	// Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
	// with 0 has no place for its extra digit, so it is a Structure error.
	if len(s) == 10 {
		if s[0] != '0' {
			return Structure
		}
		s = s[1:]
	}
	// The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
	// is no check digit to apply.
	if s[0] == '0' {
		return Structure
	}
	return none
}

// isRustWhiteSpace reports whether r is in the Unicode White_Space set, which is what Rust's
// str trim removes.
func isRustWhiteSpace(r rune) bool {
	switch {
	case r >= 0x09 && r <= 0x0D, r == ' ', r == 0x85, r == 0xA0, r == 0x1680:
		return true
	case r >= 0x2000 && r <= 0x200A, r == 0x2028, r == 0x2029, r == 0x202F, r == 0x205F, r == 0x3000:
		return true
	}
	return false
}

// compactUnchecked reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and
// entry; any other form only loses its separators.
func compactUnchecked(value string) string {
	// Trim white space as Rust's str trim does (the Unicode White_Space set).
	// start is the first byte of the first non-space character; end is just past the last
	// one (the start of the character that follows it, or the end of the string).
	start, end := len(value), len(value)
	seen, lastKept := false, false
	for i, r := range value {
		if lastKept {
			end = i
		}
		lastKept = !isRustWhiteSpace(r)
		if lastKept && !seen {
			start = i
			seen = true
		}
	}
	if lastKept {
		end = len(value)
	}
	if !seen {
		start, end = 0, 0
	}
	trimmed := value[start:end]
	// Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
	var parts []string
	from := 0
	for i := 0; i < len(trimmed); i++ {
		if trimmed[i] == '-' {
			parts = append(parts, trimmed[from:i])
			from = i + 1
		}
	}
	parts = append(parts, trimmed[from:])
	// Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
	// at most four digits each (the leading zeros are often omitted when written).
	if len(parts) == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2]) &&
		len(parts[0]) == 1 && len(parts[1]) <= 4 && len(parts[2]) <= 4 {
		// Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
		pad := func(p string) string {
			for len(p) < 4 {
				p = "0" + p
			}
			return p
		}
		return parts[0] + pad(parts[1]) + pad(parts[2])
	}
	// Any other written form: just remove separators and let validateCompact judge it.
	return stripSeparators(value)
}
// TESTS
func TestReadsTheDashedForm(t *testing.T) {
	// The dashed form with short parts is zero-padded to nine digits.
	if got := Compact("1-613-584"); got != "106130584" {
		t.Errorf("Compact(1-613-584) = %q, want 106130584", got)
	}
	// That padded form is then accepted.
	expect(t, "1-613-584", none)
	// Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
	if got := Compact("\u00a01-613-584\u3000"); got != "106130584" {
		t.Errorf("Compact(nbsp) = %q, want 106130584", got)
	}
	expect(t, "\u00a01-613-584\u3000", none)
	expect(t, "\u001c1-613-584", Characters)
	expect(t, "\xc0\xa01-613-584", Characters)
	// The ten-digit form with a leading zero is accepted.
	expect(t, "0106130584", none)
	// After the leading zero is dropped, province 0 remains, which does not exist.
	expect(t, "0006130584", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "10613058", Length)
}

// ==== guatemala-codigo-unico-de-identificacion
func validateCompact(s string) ErrorKind {
	// Number of municipalities in each of the 22 departments, indexed by department code
	// minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
	municipalities := [22]int{17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17}
	// Digits only (else Characters), thirteen of them (else Length).
	if e := checkDigits(s, 13); e != none {
		return e
	}
	// Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
	// (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
	department := field(s[9:11])
	municipality := field(s[11:13])
	// Look up the municipality count for the department; department 00 underflows and codes
	// above 22 fall off the table, both reported as Structure.
	if department < 1 || department > len(municipalities) {
		return Structure
	}
	count := municipalities[department-1]
	// The municipality must be 01 up to that department's count, else Structure.
	if municipality >= 1 && municipality <= count {
		return none
	}
	return Structure
}
// TESTS
func TestChecksDepartmentAndMunicipality(t *testing.T) {
	// Department 23 does not exist.
	expect(t, "2643138602301", Structure)
	// Department 01 has only 17 municipalities, so 18 is out of range.
	expect(t, "2643138600118", Structure)
	// Municipality 17, the last one in department 01, is accepted.
	expect(t, "2643138600117", none)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "264313860010", Length)
}

// ==== mauritius-national-identity-card-number
func validateCompact(s string) ErrorKind {
	// The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
	// Only the first 17 entries (0-9, A-G) can appear as a check character.
	const alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	// Only digits and upper-case letters may appear.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Letter + DDMMYY + six-digit serial + check character = 14.
	if len(s) != 14 {
		return Length
	}
	// Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
	// digits. Anything else is a Structure error.
	if s[0] < 'A' || s[0] > 'Z' || !isDigits(s[1:13]) {
		return Structure
	}
	// Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
	// month-day pair is checked (29 February always allowed); else a Date error.
	if !isMonthDay(field(s[3:5]), field(s[1:3])) {
		return Date
	}
	// Value of a character: its index in the alphabet (always found, since s is upper alnum).
	value := func(c byte) int {
		for i := 0; i < len(alphabet); i++ {
			if alphabet[i] == c {
				return i
			}
		}
		return 0
	}
	// Weighted sum of positions 0-12 with weights 14 down to 2.
	sum := 0
	for i := 0; i < 13; i++ {
		sum += value(s[i]) * (14 - i)
	}
	// The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
	index := (17 - sum%17) % 17
	// The last character (position 13) must be the alphabet entry at index, else a Checksum
	// error.
	if alphabet[index] == s[13] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksDateAndCheckCharacter(t *testing.T) {
	// A wrong check character is rejected.
	expect(t, "J0101801234566", Checksum)
	// Day 32 is not a real day of the month.
	expect(t, "J3201801234565", Date)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "J010180123456", Length)
	expect(t, "00101801234565", Structure)
}

// ==== ghana-card-personal-identification-number
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear once the hyphens are removed.
	if !isUpperAlnum(s) {
		return Characters
	}
	// Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
	if len(s) < 12 || len(s) > 14 {
		return Length
	}
	// Positions 0-2 are the country prefix (letters) and everything up to the last character
	// is digits. The final character is left unchecked because its algorithm is unpublished.
	if isUpper(s[:3]) && isDigits(s[3:len(s)-1]) {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "00000000000000000000", Length)
	expect(t, "0HA1234567891", Structure)
}

// ==== ityopya-fayda-identification-number
func validateCompact(s string) ErrorKind {
	// Format only: twelve digits. No check digit is applied because none is published.
	return checkDigits(s, 12)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "12345678901", Length)
}

// ==== bangladesh-national-identity-card
func validateCompact(s string) ErrorKind {
	// Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
	// because none is published.
	return checkDigits(s, 10, 13, 17)
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "123456789", Length)
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
func validateCompact(s string) ErrorKind {
	// Digits only (else Characters), fourteen of them (else Length).
	if e := checkDigits(s, 14); e != none {
		return e
	}
	// Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
	// other values are a Structure error. No check digit is applied because none is published.
	if s[0] >= '1' && s[0] <= '6' {
		return none
	}
	return Structure
}
// TESTS
func TestCoversWorkedCases(t *testing.T) {
	expect(t, "3123456789012", Length)
	expect(t, "01234567890123", Structure)
}

// ==== sri-lanka-national-identity-card
func validateCompact(s string) ErrorKind {
	// Only digits and upper-case letters may appear (the old form ends in V or X).
	if !isUpperAlnum(s) {
		return Characters
	}
	// Pick out the three-digit day-of-year field according to the form:
	// old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
	// new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
	// any other length is Length.
	var day int
	switch {
	case len(s) == 10 && isDigits(s[:9]) && (s[9] == 'V' || s[9] == 'X'):
		day = field(s[2:5])
	case len(s) == 12 && isDigits(s):
		day = field(s[4:7])
	case len(s) == 10 || len(s) == 12:
		return Structure
	default:
		return Length
	}
	// The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
	// error. No check digit is applied because none is published.
	if (day >= 1 && day <= 366) || (day >= 501 && day <= 866) {
		return none
	}
	return Date
}
// TESTS
func TestAcceptsBothForms(t *testing.T) {
	// The twelve-digit form issued since 2016.
	expect(t, "197419202757", none)
	// Day 399 falls between the male and female ranges.
	expect(t, "743992757V", Date)
	// The old form must end in V or X.
	expect(t, "742192757Q", Structure)
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "742192757", Length)
}
