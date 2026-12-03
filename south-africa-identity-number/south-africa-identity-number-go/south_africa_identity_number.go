// Package south_africa_identity_number validates the South African Identity Number of South Africa
// (South African Identity Number).
//
// Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four
// encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0
// citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern
// cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.
//
// Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit,
// and a Luhn check digit.
//
// The rules are tried in order and the first one broken is reported:
//
//   - Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//   - Length: too few or too many characters once separators are removed.
//   - Date: the embedded date of birth is not a real calendar date.
//   - Structure: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//   - Checksum: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//
// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
// that passes is well formed; it does not prove that the identifier was issued.
//
// This module is the Go twin of the Rust crate south-africa-identity-number: same rules, same error
// kinds, same worked examples. The contract is in spec/index.md.
package south_africa_identity_number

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

// Validate validates a South African Identity Number (South Africa). The value is first reduced to
// its Compact form; the rules then run in order and the first one broken is returned as an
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

// Compact returns the form that is validated and stored. The identifier with its separators (space,
// dot, dash, slash) removed; nothing else is touched. It never fails: validation, not
// normalization, decides whether a value is acceptable. Applying it twice gives the same result as
// applying it once.
func Compact(value string) string {
	return compactUnchecked(value)
}

// SouthAfricaIdentityNumber is a South African Identity Number (South Africa) that has passed
// Validate, held in its Compact form. Make one with Parse; two spellings of one identifier give
// equal values. The zero value holds an empty string and was never validated.
type SouthAfricaIdentityNumber struct {
	value string
}

// Parse validates the identifier and keeps its Compact form. The error, when not nil, is the
// ErrorKind of the first rule broken.
func Parse(value string) (SouthAfricaIdentityNumber, error) {
	normalized := compactUnchecked(value)
	if k := validateCompact(normalized); k != none {
		return SouthAfricaIdentityNumber{}, k
	}
	return SouthAfricaIdentityNumber{value: normalized}, nil
}

// String returns the Compact form, without separators.
func (id SouthAfricaIdentityNumber) String() string {
	return id.value
}

// MarshalText returns the Compact form, so encoding/json writes the identifier as a string.
func (id SouthAfricaIdentityNumber) MarshalText() ([]byte, error) {
	return []byte(id.value), nil
}

// UnmarshalText validates the text as Parse does.
func (id *SouthAfricaIdentityNumber) UnmarshalText(text []byte) error {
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

// luhnValid reports whether digits (check digit last) passes the Luhn check (ISO/IEC 7812-1).
func luhnValid(digits string) bool {
	if !isDigits(digits) {
		return false
	}
	sum := 0
	for i := 0; i < len(digits); i++ {
		d := int(digits[len(digits)-1-i]) - '0'
		if i%2 == 1 {
			d *= 2
			if d > 9 {
				d -= 9
			}
		}
		sum += d
	}
	return sum%10 == 0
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
