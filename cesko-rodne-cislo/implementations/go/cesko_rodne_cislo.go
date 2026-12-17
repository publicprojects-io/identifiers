// Package cesko_rodne_cislo validates the Birth Number / National Identification Number of Czech
// Republic (Rodné číslo (RČ)).
//
// Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of
// birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial
// numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for
// people born before 1 January 1954). A ten-digit number must be divisible by 11.
//
// YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
// divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
// The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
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
// This module is the Go twin of the Rust crate cesko-rodne-cislo: same rules, same error kinds,
// same worked examples. The contract is in spec/index.md.
package cesko_rodne_cislo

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

// Validate validates a Birth Number / National Identification Number (Czech Republic). The value is
// first reduced to its Compact form; the rules then run in order and the first one broken is
// returned as an ErrorKind. It returns nil when every rule passes. A passing value is well formed;
// it is not proof that the identifier was issued.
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

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// CeskoRodneCislo is a Birth Number / National Identification Number (Czech Republic) that has
// passed Validate, held in its Compact form. Make one with Parse; two spellings of one identifier
// give equal values. The zero value holds an empty string and was never validated.
type CeskoRodneCislo struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (CeskoRodneCislo, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return CeskoRodneCislo{}, k
	}
	return CeskoRodneCislo{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id CeskoRodneCislo) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id CeskoRodneCislo) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *CeskoRodneCislo) UnmarshalText(text []byte) error {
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

// compactUnchecked removes separators; see Compact.
func compactUnchecked(value string) string {
	return stripSeparators(value)
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier module carries its own copy of the helpers it uses, so the
// modules share no code and have no dependencies.

// stripSeparators returns the identifier with its separators (space, dot, dash, slash)
// removed; nothing else is touched.
func stripSeparators(value string) string {
	out := make([]byte, 0, len(value))
	for i := 0; i < len(value); i++ {
		switch value[i] {
		case ' ', '.', '-', '/':
		default:
			out = append(out, value[i])
		}
	}
	return string(out)
}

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

// checkDigits requires every byte to be a digit (else Characters) and the length to be one of
// the allowed lengths (else Length); it returns none when both hold.
func checkDigits(s string, lengths ...int) ErrorKind {
	if !isDigits(s) {
		return Characters
	}
	for _, length := range lengths {
		if len(s) == length {
			return none
		}
	}
	return Length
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
