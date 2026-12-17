// Package italia_codice_fiscale validates the Italian Fiscal Code (CF) of Italy (Codice Fiscale
// (CF)).
//
// Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
// letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
// for women), place of birth (4-character Belfiore code), and a final check letter. Example:
// RSSMRA62B25E205I.
//
// Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the
// day (plus 40 for a woman), the place code, and a check letter from the odd and even position
// tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back
// before the date is checked.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Date: the embedded date of birth is not a real calendar date.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate italia-codice-fiscale: same rules, same error kinds,
// same worked examples. The contract is in spec/index.md.
package italia_codice_fiscale

// ErrorKind is why an identifier failed validation: which rule it broke. It implements error,
// and its message never contains any part of the input, so it is safe to log. The kinds are the
// same in every identifier module of this family, and match the Rust crates' Error variants.
type ErrorKind int

// none is the internal "no rule broken" result of the validator; Validate turns it into nil.
const none ErrorKind = -1

const (
	// Characters: Characters that cannot appear in this identifier. For this identifier: a character
	// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
	// letter, or a symbol.
	Characters ErrorKind = iota

	// Length: The wrong number of characters. For this identifier: too few or too many characters once
	// separators are removed.
	Length

	// Checksum: The check digit or check letter does not match. For this identifier: the check digit
	// or check letter does not match the rest of the number, which usually means a typing mistake.
	Checksum

	// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
	// embedded date of birth is not a real calendar date.
	Date

	// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
	// impossible serial). For this identifier: a rule of the scheme is broken, such as an unassigned
	// prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
	Structure
)

// Error returns a short lower-case description of the rule, the same text as the Rust crate's
// Display. It never contains any part of the input.
func (k ErrorKind) Error() string {
	switch k {
	case Characters:
		return "characters that cannot appear in this identifier"
	case Length:
		return "the wrong number of characters"
	case Checksum:
		return "the check digit or check letter does not match"
	case Date:
		return "an embedded date that is not a real calendar date"
	case Structure:
		return "a structural rule of the scheme is broken"
	}
	return "unknown error kind"
}

// String returns the kind's name, such as "Checksum".
func (k ErrorKind) String() string {
	switch k {
	case Characters:
		return "Characters"
	case Length:
		return "Length"
	case Checksum:
		return "Checksum"
	case Date:
		return "Date"
	case Structure:
		return "Structure"
	}
	return "ErrorKind(?)"
}

// Validate validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to its Compact
// form; the rules then run in order and the first one broken is returned as an ErrorKind. It
// returns nil when every rule passes. A passing value is well formed; it is not proof that the
// identifier was issued.
func Validate(value string) error {
	// Separators are removed first, then the identifier's own rules run on what remains.
	if k := validateCompact(compactUnchecked(value)); k != none {
		return k
	}
	return nil
}

// IsValid reports whether Validate accepts the identifier.
func IsValid(value string) bool {
	return Validate(value) == nil
}

// Compact returns the form that is validated and stored. The identifier as the validator reads it:
// separators removed (removes spaces only); nothing else is touched. It never fails: validation,
// not normalization, decides whether a value is acceptable. Applying it twice gives the same result
// as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// ItaliaCodiceFiscale is a Italian Fiscal Code (CF) (Italy) that has passed Validate, held in its
// Compact form. Make one with Parse; two spellings of one identifier give equal values. The zero
// value holds an empty string and was never validated.
type ItaliaCodiceFiscale struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (ItaliaCodiceFiscale, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return ItaliaCodiceFiscale{}, k
	}
	return ItaliaCodiceFiscale{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id ItaliaCodiceFiscale) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id ItaliaCodiceFiscale) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *ItaliaCodiceFiscale) UnmarshalText(text []byte) error {
	parsed, err := Parse(string(text))
	if err != nil {
		return err
	}
	*id = parsed
	return nil
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken, or none when every rule passes. It returns exactly what the
// Rust crate's validator returns for the same input.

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

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// isUpper reports whether s is non-empty and every byte is an ASCII upper-case letter.
func isUpper(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < 'A' || s[i] > 'Z' {
			return false
		}
	}
	return true
}

// isUpperAlnum reports whether s is non-empty and every byte is an ASCII digit or upper-case
// letter.
func isUpperAlnum(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z')) {
			return false
		}
	}
	return true
}

// isCalendarDate reports whether year, month (1 to 12) and day name a real calendar day; the
// year is a full year.
func isCalendarDate(year, month, day int) bool {
	leap := (year%4 == 0 && year%100 != 0) || year%400 == 0
	last := 0
	switch month {
	case 1, 3, 5, 7, 8, 10, 12:
		last = 31
	case 4, 6, 9, 11:
		last = 30
	case 2:
		if leap {
			last = 29
		} else {
			last = 28
		}
	}
	return day >= 1 && day <= last
}

// isMonthDay reports whether month and day could be a real day in some year: February allows
// 29, because the century of a two-digit year is not always known.
func isMonthDay(month, day int) bool {
	return isCalendarDate(2000, month, day)
}
