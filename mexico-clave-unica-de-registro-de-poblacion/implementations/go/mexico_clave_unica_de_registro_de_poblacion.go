// Package mexico_clave_unica_de_registro_de_poblacion validates the Unique Population Registry Code
// (CURP) of Mexico (Clave Única de Registro de Población (CURP)).
//
// Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
// first letter of the first surname plus its first internal vowel; first letter of the second
// surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
// for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
// each of the first surname, second surname, and given name; then a disambiguating character and a
// trailing check digit. Required to register with IMSS, ISSSTE, and other public health
// institutions.
//
// Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
// consonant block, a disambiguating character, and a check digit from the position-weighted (18
// down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
// This module is the Go twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.
package mexico_clave_unica_de_registro_de_poblacion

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

// Validate validates a Unique Population Registry Code (CURP) (Mexico). The value is first reduced
// to its Compact form; the rules then run in order and the first one broken is returned as an
// ErrorKind. It returns nil when every rule passes. A passing value is well formed; it is not proof
// that the identifier was issued.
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
// separators removed (none; the value is taken exactly as given); nothing else is touched. It never
// fails: validation, not normalization, decides whether a value is acceptable. Applying it twice
// gives the same result as applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// MexicoClaveUnicaDeRegistroDePoblacion is a Unique Population Registry Code (CURP) (Mexico) that
// has passed Validate, held in its Compact form. Make one with Parse; two spellings of one
// identifier give equal values. The zero value holds an empty string and was never validated.
type MexicoClaveUnicaDeRegistroDePoblacion struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (MexicoClaveUnicaDeRegistroDePoblacion, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return MexicoClaveUnicaDeRegistroDePoblacion{}, k
	}
	return MexicoClaveUnicaDeRegistroDePoblacion{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id MexicoClaveUnicaDeRegistroDePoblacion) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id MexicoClaveUnicaDeRegistroDePoblacion) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *MexicoClaveUnicaDeRegistroDePoblacion) UnmarshalText(text []byte) error {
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

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// isDigits reports whether s is non-empty and every byte is an ASCII digit.
func isDigits(s string) bool {
	if len(s) == 0 {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < '0' || s[i] > '9' {
			return false
		}
	}
	return true
}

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

// number returns the decimal value of an all-digit string; a value too large saturates at MaxUint64.
func number(s string) uint64 {
	const maxUint64 = ^uint64(0)
	var n uint64
	for i := 0; i < len(s); i++ {
		d := uint64(s[i] - '0')
		if n > (maxUint64-d)/10 {
			n = maxUint64
		} else {
			n = n*10 + d
		}
	}
	return n
}

// field returns the decimal value of a short all-digit field (a day, a month, a year); saturates at MaxInt32.
func field(s string) int {
	const maxInt32 = 1<<31 - 1
	n := number(s)
	if n > maxInt32 {
		return maxInt32
	}
	return int(n)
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
